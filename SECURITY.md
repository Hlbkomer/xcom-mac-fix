# Security and reporting

The installer runs as your account and uses a separate Wine prefix. It checks
fixed SHA-256 values for the Mach9 runtime, Wine Mono and first-party helper
binaries, checks the Mach9 app signature, and downloads the mutable Steam
installer over HTTPS from Valve. The release ZIP includes a checksum manifest.
The ZIP and Finder preview DMG each have a separate SHA-256 checksum on the
release page. The preview app uses an ad hoc signature and has no Apple
notarization. The ZIP installer remains available if macOS blocks the app.

Windows processes under Wine have the access of your macOS account. Treat the
prefix as an application directory with private account data. Steam handles
sign-in in its own window. The project does not package personal files, Steam
account data or game assets.

For technical problems, report the Mac chip, macOS version, release version,
game mode, resolution and failure stage. Share only relevant, redacted log
excerpts. For security reports use the repository's private vulnerability
reporting form if enabled, or contact the maintainer privately.
