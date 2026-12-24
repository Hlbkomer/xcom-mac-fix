#!/bin/bash
# Install XCOM Mac Fix into its own Mach9 directory. Copyright 2026 Hlbkomer, MIT.
set -euo pipefail
VERSION="0.8.0"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT="$HOME/Library/Application Support/XCOM Mac Fix Mach9"
WINE_FILE=wine-v0.8.1-macos-arm64.tar.xz
WINE_URL="https://github.com/athei/mach9/releases/download/v0.8.1/$WINE_FILE"
WINE_SHA=8919bf14223fe977c82be975122d651f3c5d4e9508d28d2f9ad1a7598b933a25
MONO_FILE=wine-mono-11.3.0-arm64.msi
MONO_URL="https://github.com/wine-mono/wine-mono/releases/download/wine-mono-11.3.0/$MONO_FILE"
MONO_SHA=b0c47d374efaf22cbff76cb10488ac2d1627b067e085aef7acec573884120e0f
STEAM_URL=https://cdn.fastly.steamstatic.com/client/installer/SteamSetup.exe
FPSBAR_SHA=6f2a2a09e9c56a0f96647d718c18e75b46da7c9148d277e22c9481b138e30b45
XCLICK_SHA=d0d616640daaaba9ff232c138f44f53535dca7681454895cc12c59bfe7c3ff7f
DESKTOP=1
DRY=0
CACHE=""
usage() { echo 'Usage: ./install.sh [--dry-run] [--no-desktop] [--cache DIRECTORY]'; }
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
while [ "$#" -gt 0 ]; do
  case "$1" in
    --help|-h) usage; exit 0;;
    --dry-run) DRY=1;;
    --no-desktop) DESKTOP=0;;
    --cache) [ "$#" -gt 1 ] || die '--cache needs a directory'; CACHE="$2"; shift;;
    *) usage >&2; die "Unknown option $1";;
  esac
  shift
done
check_hash() {
  local actual
  actual="$(/usr/bin/shasum -a 256 < "$1")"
  [ "${actual%% *}" = "$2" ] || die "SHA-256 mismatch: $1"
}
fetch() {
  /usr/bin/curl --fail --location --retry 2 --proto '=https' --proto-redir '=https' \
    --connect-timeout 20 --max-time 600 --output "$2" "$1"
}
pinned_asset() {
  local name="$1" url="$2" sha="$3" dest="$4"
  if [ -n "$CACHE" ] && [ -f "$CACHE/$name" ]; then /bin/cp "$CACHE/$name" "$dest"
  else fetch "$url" "$dest"; fi
  check_hash "$dest" "$sha"
}
[ "$(/usr/bin/uname -m)" = arm64 ] || die 'Apple Silicon is required. Run the installer in a native Terminal session.'
macos="$(/usr/bin/sw_vers -productVersion)"
supported=0
if [[ "$macos" =~ ^[0-9]+\.[0-9]+ ]] && [ "${macos%%.*}" -ge 27 ]; then supported=1; fi
[ -z "$CACHE" ] || [ -d "$CACHE" ] || die "Cache directory does not exist: $CACHE"
check_hash "$HERE/mach9/bin/fpsbar" "$FPSBAR_SHA"
check_hash "$HERE/mach9/bin/xclick.exe" "$XCLICK_SHA"
[ -f "$HERE/mach9/play.sh" ] && [ -f "$HERE/mach9/env.sh" ] && [ -f "$HERE/mach9/mtlhud-fps.sh" ] || die 'Installer files are incomplete.'
[ ! -L "$ROOT" ] || die "Installation path is a symlink: $ROOT"
installed_version=''
if [ -e "$ROOT" ]; then
  if [ -f "$ROOT/release-version" ]; then installed_version="$(cat "$ROOT/release-version")"; fi
  case "$installed_version" in
    0.6.0|0.7.0|"$VERSION") ;;
    *) die "Installation path already exists: $ROOT. Move it aside before installing.";;
  esac
  [ -x "$ROOT/play.sh" ] && [ -f "$ROOT/env.sh" ] && [ -x "$ROOT/wine/bin/wine" ] || \
    die "Installation path already exists: $ROOT. Move it aside before installing."
fi
SHORTCUT="$HOME/Desktop/XCOM Enemy Within (Mach9).command"
if [ "$DESKTOP" = 1 ] && { [ -L "$SHORTCUT" ] || { [ -e "$SHORTCUT" ] && ! cmp -s "$HERE/mach9/play.command" "$SHORTCUT"; }; }; then
  die "Desktop shortcut already exists: $SHORTCUT. Use --no-desktop or move it aside."
fi
printf 'XCOM Mac Fix %s | Mach9 v0.8.1 | macOS %s\nInstall: %s\n' "$VERSION" "$macos" "$ROOT"
if [ "$DRY" = 1 ]; then
  if [ "$supported" = 0 ]; then echo 'This Mac needs macOS 27 or later to install Mach9 v0.8.1.'; fi
  if [ -n "$installed_version" ]; then
    echo 'Would update the launcher and keep the existing Mach9 runtime and Steam library.'
  else
    echo 'Would install the verified ARM64 Mach9 runtime, Wine Mono and Windows Steam in a separate prefix.'
  fi
  echo 'Retina Mode, the FPS box and CSV logging default to off on a new installation.'
  exit 0
fi
[ "$supported" = 1 ] || die 'Mach9 v0.8.1 requires macOS 27 or later. See the legacy release for older versions.'
umask 077
if [ -z "$installed_version" ]; then
  parent="$(dirname "$ROOT")"
  mkdir -p "$parent"
  stage="$(mktemp -d "$parent/.xcom-mach9.XXXXXXXX")"
  install_log="$(mktemp "${TMPDIR:-/tmp}/xcom-mach9-install.XXXXXXXX")"
  cleanup() {
    local code="${1:-$?}"
    trap - EXIT
    if [ "$code" -ne 0 ]; then printf 'Installer diagnostics: %s\n' "$install_log" >&2; fi
    /bin/rm -rf -- "$stage"
    exit "$code"
  }
  trap cleanup EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  log="$install_log"
  pinned_asset "$WINE_FILE" "$WINE_URL" "$WINE_SHA" "$stage/$WINE_FILE"
  pinned_asset "$MONO_FILE" "$MONO_URL" "$MONO_SHA" "$stage/$MONO_FILE"
  fetch "$STEAM_URL" "$stage/SteamSetup.exe"
  [ "$(/usr/bin/head -c 2 "$stage/SteamSetup.exe")" = MZ ] || die 'Valve download is not a Windows executable.'
  /usr/bin/tar -xf "$stage/$WINE_FILE" -C "$stage"
  /usr/bin/codesign --verify --strict "$stage/wine/wine.app" >> "$log" 2>&1 || die 'Mach9 signature verification failed.'
  /bin/cp -R "$HERE/mach9/bin" "$stage/bin"
  /bin/cp "$HERE/mach9/"{env.sh,play.sh,mtlhud-fps.sh} "$stage/"
  # The prefix stays at its final path while Wine creates it. The provisioner
  # owns this newly created directory until it writes the release marker.
  mkdir "$ROOT" || die "Install path appeared during setup: $ROOT"
  owned=1
  rollback() {
    local code=$?
    trap - EXIT
    if [ "$owned" = 1 ]; then
      WINEPREFIX="$ROOT/prefix" /usr/bin/timeout 20 "$ROOT/wine/bin/wineserver" -k >> "$log" 2>&1 || true
      /bin/mv "$ROOT" "$stage/incomplete" || true
    fi
    cleanup "$code"
  }
  trap rollback EXIT
  /bin/mv "$stage/"{wine,bin,env.sh,play.sh,mtlhud-fps.sh} "$ROOT/"
  . "$ROOT/env.sh"
  echo 'Installing Wine Mono and Windows Steam. You will sign in directly in Steam.'
  echo 'Steam terms: https://store.steampowered.com/subscriber_agreement/'
  /usr/bin/timeout 180 "$WINE" msiexec /i "$stage/$MONO_FILE" /qn /norestart >> "$log" 2>&1
  [ -d "$WINEPREFIX/drive_c/windows/mono/mono-2.0" ] || die 'Wine Mono did not install.'
  # Wine links these folders to the Mac by default. Keep game Documents in this prefix.
  for documents in "$WINEPREFIX"/drive_c/users/*/Documents; do
    if [ -L "$documents" ]; then /bin/rm -- "$documents"; mkdir "$documents"; fi
  done
  /usr/bin/timeout 180 "$WINE" "$stage/SteamSetup.exe" /S >> "$log" 2>&1
  [ -f "$STEAM" ] || die 'Steam installer did not create Steam.exe.'
  /usr/bin/timeout 20 "$WINESERVER" -k >> "$log" 2>&1
  /usr/bin/timeout 20 "$WINESERVER" -w >> "$log" 2>&1
  mkdir "$ROOT/logs"
  /bin/cp "$log" "$ROOT/logs/install.log"
  printf '%s\n' "$VERSION" > "$ROOT/release-version"
  owned=0
  /bin/rm -- "$install_log"
  trap cleanup EXIT
elif ! cmp -s "$HERE/mach9/play.sh" "$ROOT/play.sh" || [ "$installed_version" != "$VERSION" ]; then
  # Update in place without touching Steam, saves, or the running Wine runtime.
  stage="$(mktemp -d "$ROOT/.launcher-update.XXXXXXXX")"
  trap '/bin/rm -rf -- "$stage"' EXIT
  /usr/bin/install -m 755 "$HERE/mach9/play.sh" "$stage/play.sh"
  printf '%s\n' "$VERSION" > "$stage/release-version"
  /bin/mv -f -- "$stage/play.sh" "$ROOT/play.sh"
  /bin/mv -f -- "$stage/release-version" "$ROOT/release-version"
  echo 'Launcher updated. Your existing Steam library is ready to use.'
fi
if [ "$DESKTOP" = 1 ] && [ ! -e "$SHORTCUT" ]; then
  (set -o noclobber; cat "$HERE/mach9/play.command" > "$SHORTCUT")
  chmod 755 "$SHORTCUT"
fi
printf 'Ready. Open the Mach9 desktop shortcut or run:\n  %q\n' "$ROOT/play.sh"
