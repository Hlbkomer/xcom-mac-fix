import AppKit

private struct Setup {
    enum Stage: Equatable { case install, steam, play }

    let home: URL
    private let files = FileManager.default

    var root: URL { home.appendingPathComponent("Library/Application Support/XCOM Mac Fix Mach9") }
    var logs: URL { home.appendingPathComponent("Library/Logs/XCOM Mac Fix") }
    var launcher: URL { root.appendingPathComponent("play.sh") }

    var stage: Stage {
        let prefix = root.appendingPathComponent("prefix/drive_c")
        let steam = prefix.appendingPathComponent("Program Files (x86)/Steam")
        guard files.isExecutableFile(atPath: launcher.path),
              files.fileExists(atPath: root.appendingPathComponent("env.sh").path),
              files.isExecutableFile(atPath: root.appendingPathComponent("wine/bin/wine").path),
              files.fileExists(atPath: root.appendingPathComponent("release-version").path),
              files.fileExists(atPath: prefix.appendingPathComponent("windows/mono/mono-2.0").path),
              files.fileExists(atPath: steam.appendingPathComponent("Steam.exe").path)
        else { return .install }

        let library = steam.appendingPathComponent("steamapps")
        if files.fileExists(atPath: library.appendingPathComponent("appmanifest_200510.acf").path),
           files.fileExists(atPath: library.appendingPathComponent(
            "common/XCom-Enemy-Unknown/XEW/Binaries/Win32/XComEW.exe").path) {
            return .play
        }
        return .steam
    }
}

@MainActor
private final class App: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let setup = Setup(home: FileManager.default.homeDirectoryForCurrentUser)
    private var window: NSWindow!
    private let descriptionLabel = NSTextField(wrappingLabelWithString: "")
    private let status = NSTextField(wrappingLabelWithString: "")
    private let action = NSButton(title: "Install", target: nil, action: nil)
    private let steam = NSButton(title: "Open Steam", target: nil, action: nil)
    private let openLog = NSButton(title: "Open Log", target: nil, action: nil)
    private let retina = NSButton(checkboxWithTitle: "Retina Mode", target: nil, action: nil)
    private let fps = NSButton(checkboxWithTitle: "Show FPS and save a CSV during play", target: nil, action: nil)
    private let progress = NSProgressIndicator()
    private var process: Process?
    private var refreshTimer: Timer?
    private var lastLog: URL?
    private var showingSteamUpdateHint = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        let title = NSTextField(labelWithString: "XCOM: Enemy Within")
        title.font = .systemFont(ofSize: 24, weight: .semibold)
        descriptionLabel.font = .systemFont(ofSize: 14)
        status.textColor = .secondaryLabelColor
        status.font = .systemFont(ofSize: 13)
        action.bezelStyle = .rounded
        action.keyEquivalent = "\r"
        action.target = self
        action.action = #selector(performAction)
        steam.bezelStyle = .rounded
        steam.target = self
        steam.action = #selector(openSteam)
        openLog.bezelStyle = .rounded
        openLog.target = self
        openLog.action = #selector(showLog)
        retina.state = UserDefaults.standard.bool(forKey: "retinaMode") ? .on : .off
        retina.target = self
        retina.action = #selector(saveRetinaPreference)
        retina.toolTip = "Makes higher resolutions available in the game. Exit Windows Steam before changing modes."
        fps.state = UserDefaults.standard.bool(forKey: "captureFPS") ? .on : .off
        fps.target = self
        fps.action = #selector(saveFPSPreference)
        progress.style = .spinning
        progress.controlSize = .small
        progress.isDisplayedWhenStopped = false
        progress.setContentHuggingPriority(.required, for: .horizontal)
        let activity = NSStackView(views: [progress, status])
        activity.alignment = .centerY
        activity.spacing = 8
        let buttons = NSStackView(views: [action, steam, NSView(), openLog])
        buttons.spacing = 8
        let options = NSStackView(views: [retina, fps])
        options.orientation = .vertical
        options.alignment = .leading
        options.spacing = 8
        let contents = NSStackView(views: [title, descriptionLabel, options, activity, buttons])
        contents.orientation = .vertical
        contents.alignment = .leading
        contents.spacing = 17
        contents.translatesAutoresizingMaskIntoConstraints = false
        let view = NSView()
        view.addSubview(contents)
        NSLayoutConstraint.activate([
            contents.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 25),
            contents.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -25),
            contents.topAnchor.constraint(equalTo: view.topAnchor, constant: 24),
            contents.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -24),
            descriptionLabel.widthAnchor.constraint(equalTo: contents.widthAnchor),
            activity.widthAnchor.constraint(equalTo: contents.widthAnchor),
            buttons.widthAnchor.constraint(equalTo: contents.widthAnchor),
        ])
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 525, height: 300),
                          styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "XCOM Mac Fix"
        window.contentView = view
        window.delegate = self
        window.isReleasedWhenClosed = false
        window.center()
        let menu = NSMenu()
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Quit XCOM Mac Fix", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu
        menu.addItem(appMenuItem)
        NSApp.mainMenu = menu
        let keys: [URLResourceKey] = [.contentModificationDateKey]
        if let logs = try? FileManager.default.contentsOfDirectory(at: setup.logs, includingPropertiesForKeys: keys) {
            lastLog = logs.filter { $0.lastPathComponent.hasPrefix("session-") && $0.pathExtension == "log" }
                .max { first, second in
                    let a = (try? first.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                    let b = (try? second.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                    return a < b
                }
        }
        refresh()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        mayClose() ? .terminateNow : .terminateCancel
    }
    func windowShouldClose(_ sender: NSWindow) -> Bool { mayClose() }
    private func mayClose() -> Bool {
        guard process != nil else { return true }
        status.stringValue = "Keep this window open until the current step finishes."
        return false
    }

    private func refresh() {
        let stage = setup.stage
        if stage != .steam && showingSteamUpdateHint {
            status.stringValue = ""
            showingSteamUpdateHint = false
        }
        switch stage {
        case .install:
            action.title = "Install"
            descriptionLabel.stringValue = "Set up Mach9, Wine Mono and Windows Steam. You’ll sign in to Steam to install your Steam copy of XCOM with Enemy Within."
        case .steam:
            action.title = "Open Steam"
            descriptionLabel.stringValue = "Sign in to Windows Steam. Install XCOM: Enemy Unknown with Enemy Within in Steam’s default library. Come back here when the download finishes."
        case .play:
            action.title = "Play Enemy Within"
            descriptionLabel.stringValue = "Start your Steam copy of Enemy Within. If the game’s launcher stays open, choose Enemy Within there."
        }
        let busy = process != nil
        let supported = ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 27
        action.isEnabled = supported && !busy
        steam.isHidden = stage != .play
        steam.isEnabled = supported && !busy
        retina.isEnabled = supported && !busy
        fps.isEnabled = supported && !busy
        openLog.isEnabled = lastLog != nil
        if !supported { status.stringValue = "This version needs macOS 27 or later." }
    }

    @objc private func saveFPSPreference() {
        UserDefaults.standard.set(fps.state == .on, forKey: "captureFPS")
    }

    @objc private func saveRetinaPreference() {
        UserDefaults.standard.set(retina.state == .on, forKey: "retinaMode")
    }

    @objc private func showLog() {
        if let lastLog { NSWorkspace.shared.open(lastLog) }
    }

    @objc private func openSteam() {
        runLauncher(arguments: ["--steam"], message: "Opening Windows Steam…") { [weak self] in
            guard let self else { return }
            showingSteamUpdateHint = setup.stage == .steam
            status.stringValue = showingSteamUpdateHint ? "If Steam is updating, give it a moment to open." : ""
        }
    }

    @objc private func performAction() {
        switch setup.stage {
        case .install:
            guard let script = Bundle.main.resourceURL?.appendingPathComponent("installer/install.sh"),
                  FileManager.default.isExecutableFile(atPath: script.path) else {
                status.stringValue = "This copy of XCOM Mac Fix is missing its installer."
                return
            }
            run(script, arguments: ["--no-desktop"], message: "Downloading and installing. This may take a few minutes…") { [weak self] in
                self?.status.stringValue = "Setup finished. Open Steam to continue."
            }
        case .steam: openSteam()
        case .play:
            runLauncher(arguments: fps.state == .on ? ["--hud"] : [],
                        message: "Starting Enemy Within. Keep this window open while you play.") { [weak self] in
                self?.status.stringValue = "Game session ended."
            }
        }
    }

    private func runLauncher(arguments: [String], message: String, onSuccess: @escaping @MainActor () -> Void) {
        guard let script = Bundle.main.resourceURL?.appendingPathComponent("installer/mach9/play.sh"),
              FileManager.default.isExecutableFile(atPath: script.path) else {
            status.stringValue = "This copy of XCOM Mac Fix is missing its launcher."
            return
        }
        let retinaArgument = retina.state == .on ? "--retina" : "--no-retina"
        let launchArguments = ["--install-root", setup.root.path, retinaArgument] + arguments
        run(script, arguments: launchArguments, message: message, onSuccess: onSuccess)
    }

    private func run(_ script: URL, arguments: [String], message: String, onSuccess: @escaping @MainActor () -> Void) {
        guard process == nil else { return }
        showingSteamUpdateHint = false
        do {
            try FileManager.default.createDirectory(at: setup.logs, withIntermediateDirectories: true,
                                                    attributes: [.posixPermissions: 0o700])
            let log = setup.logs.appendingPathComponent("session-\(UUID().uuidString).log")
            try Data().write(to: log, options: .withoutOverwriting)
            let output = try FileHandle(forWritingTo: log)
            lastLog = log
            let child = Process()
            child.executableURL = script
            child.arguments = arguments
            child.currentDirectoryURL = script.deletingLastPathComponent()
            child.standardInput = FileHandle.nullDevice
            child.standardOutput = output
            child.standardError = output
            child.terminationHandler = { [weak self] child in
                let code = child.terminationStatus
                try? output.close()
                Task { @MainActor in
                    guard let self else { return }
                    self.process = nil
                    self.progress.stopAnimation(nil)
                    switch code {
                    case 0:
                        onSuccess()
                    case 75:
                        self.status.stringValue = "Choose Steam → Exit in Windows Steam, then try again to change Retina Mode."
                    default:
                        self.status.stringValue = "This step stopped (code \(code)). Open Log for details."
                    }
                    self.refresh()
                }
            }
            do { try child.run() }
            catch {
                try? output.write(contentsOf: Data("\(error)\n".utf8))
                try? output.close()
                throw error
            }
            process = child
            status.stringValue = message
            progress.startAnimation(nil)
        } catch {
            status.stringValue = "Couldn’t start: \(error.localizedDescription)"
        }
        refresh()
    }
}

let app = NSApplication.shared
private let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
