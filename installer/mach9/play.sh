#!/bin/bash
# Start the Steam copy of Enemy Within with Mach9. MIT.
set -euo pipefail
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/env.sh"
FPS=0
HUD=0
STEAM_ONLY=0
CHECK=0
usage() {
  cat <<'HELP'
Usage: play.sh [--hud | --fps] [--steam | --check]
  --hud     Show the FPS box and write a session CSV.
  --fps     Write a session CSV.
  --steam   Open this installation's Steam for sign-in, install or repair.
  --check   Check installed files without opening Wine.
HELP
}
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
for arg in "$@"; do
  case "$arg" in
    --help|-h) usage; exit 0;;
    --hud) HUD=1; FPS=1;;
    --fps) FPS=1;;
    --steam) STEAM_ONLY=1;;
    --check) CHECK=1;;
    *) usage >&2; die "Unknown option $arg";;
  esac
done
[ -x "$WINE" ] && [ -x "$WINESERVER" ] && [ -f "$STEAM" ] && [ -d "$WINEPREFIX/drive_c/windows/mono/mono-2.0" ] || die 'Run install.sh first.'
[ -x "$ROOT/bin/fpsbar" ] && [ -f "$ROOT/bin/xclick.exe" ] && [ -x "$ROOT/mtlhud-fps.sh" ] || die 'Launcher helpers are missing.'
if [ "$CHECK" = 1 ]; then printf 'Mach9, Wine Mono and Windows Steam files are present.\n'; exit 0; fi
umask 077
export WINE_COMPATDB_FILE="$ROOT/compatdb.conf"
/usr/bin/shlock -f "$ROOT/play.lock" -p "$$" || die 'Another Mach9 launcher is already running.'
FPS_PID=''
TRACE_PID=''
RULES_TMP=''
cleanup() {
  if [ -n "$FPS_PID" ]; then kill "$FPS_PID" 2>/dev/null || true; wait "$FPS_PID" 2>/dev/null || true; fi
  if [ -n "$TRACE_PID" ]; then kill "$TRACE_PID" 2>/dev/null || true; wait "$TRACE_PID" 2>/dev/null || true; fi
  if [ -n "$RULES_TMP" ]; then /bin/rm -f -- "$RULES_TMP"; fi
  /bin/rm -f -- "$ROOT/play.lock"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
servers="$(/bin/ps -axo comm= | /usr/bin/awk '$0 ~ /(^|\/)wineserver$/ { sub(/^ +/, ""); print }')"
physical_server="$(cd "$ROOT/wine/bin" && pwd -P)/wineserver"
while IFS= read -r server; do
  [ -n "$server" ] || continue
  case "$server" in "$ROOT/wine/"*) ;; *) die 'Quit the other Wine or CrossOver session before starting Mach9.';; esac
  # Check the resolved executable, including the path's possible dot segments.
  [ "$(cd "$(dirname "$server")" && pwd -P)/wineserver" = "$physical_server" ] || die 'Another Wine server is active.'
done <<< "$servers"
steam_running() {
  /bin/ps -axo comm= | /usr/bin/awk -v steam="$STEAM" '{ sub(/^ +/, ""); if (tolower($0) == tolower(steam)) found=1 } END { exit !found }'
}
game_running() {
  local trace pid args
  for trace in "$GAME"/mtld3d-logs/[Xx][Cc][Oo][Mm][Ee][Ww]-*.log; do
    [ -f "$trace" ] || continue
    pid="${trace##*-}"; pid="${pid%.log}"
    [[ "$pid" =~ ^[0-9]+$ ]] || continue
    args="$(/bin/ps -p "$pid" -o args= 2>/dev/null || true)"
    if [[ "$args" =~ [Xx][Cc][Oo][Mm][Ee][Ww]\.exe ]]; then return 0; fi
  done
  return 1
}
game_running && die 'Enemy Within is already running.'
RULES_TMP="$(mktemp "$ROOT/.compatdb.XXXXXXXX")"
printf '%s' 'exe=XComEW.exe;d3d9=mtld3d' > "$RULES_TMP"
if [ "$FPS" = 1 ]; then printf '%s' ';env=MTL_HUD_ENABLED=1;env=MTL_HUD_LOG_ENABLED=1;env=MTL_HUD_OPACITY=0' >> "$RULES_TMP"; fi
printf '\n' >> "$RULES_TMP"
/bin/mv -f -- "$RULES_TMP" "$WINE_COMPATDB_FILE"
RULES_TMP=''
mkdir -p "$ROOT/logs"
session="$(mktemp -d "$ROOT/logs/$(date +%Y%m%d-%H%M%S).XXXXXX")"
log="$session/launch.log"
started=0
login_log="$STEAM_DIR/logs/steamui_login.txt"
login_offset=0
if ! steam_running; then
  if [ -f "$login_log" ]; then login_offset="$(stat -f %z "$login_log")"; fi
  printf 'Opening Windows Steam. Sign in directly in its window if asked.\n'
  (cd "$STEAM_DIR" && exec /usr/bin/nohup "$WINE" "$STEAM") >> "$log" 2>&1 < /dev/null &
  started=1
fi
if [ "$STEAM_ONLY" = 1 ] || [ ! -f "$STEAM_DIR/steamapps/appmanifest_$APP_ID.acf" ] || [ ! -f "$GAME/XComEW.exe" ]; then
  printf 'In Steam, install XCOM: Enemy Unknown with Enemy Within to the default library. Then open the launcher again.\n'
  exit 0
fi
printf 'XCOM: Enemy Within | Mach9 | session logs: %s\n' "$session"
if [ "$STEAM_ONLY" = 0 ]; then
  ready=0
  for ((attempt=0; attempt<300; attempt++)); do
    if [ -f "$login_log" ]; then
      [ "$(stat -f %z "$login_log")" -ge "$login_offset" ] || login_offset=0
      state="$(tail -c +"$((login_offset+1))" "$login_log" | awk '/SetLoginState:/ {sub(/.*SetLoginState: /, ""); sub(/ .*/, ""); state=$0} END {print state}')"
      if [ "$state" = Success ]; then ready=1; break; fi
    fi
    sleep 1
  done
  [ "$ready" = 1 ] || die "Steam sign-in did not finish. Check Steam, then retry. Log: $log"
fi
# Match only renderer files created after this Steam launch request.
marker="$session/start"
touch "$marker"
(cd "$STEAM_DIR" && /usr/bin/timeout 45 "$WINE" "$STEAM" -applaunch "$APP_ID") >> "$log" 2>&1 || die "Steam did not accept the launch request. Log: $log"
/usr/bin/timeout 55 "$WINE" "$ROOT/bin/xclick.exe" ew 45 >> "$log" 2>&1 || printf 'If the XCOM launcher opens, select Enemy Within in its window.\n'
renderer=''
pid=''
for ((attempt=0; attempt<120; attempt++)); do
  for candidate in "$GAME"/mtld3d-logs/[Xx][Cc][Oo][Mm][Ee][Ww]-*.log; do
    [ -f "$candidate" ] && [ "$candidate" -nt "$marker" ] || continue
    id="${candidate##*-}"; id="${id%.log}"
    [[ "$id" =~ ^[0-9]+$ ]] || continue
    grep -q 'd3d9.dll v0.19.1' "$candidate" && grep -q 'initialized as aarch64' "$candidate" || continue
    if ! kill -0 "$id" 2>/dev/null; then
      /bin/cp "$candidate" "$session/renderer.log"
      die "Enemy Within initialized Metal and exited. See $session."
    fi
    renderer="$candidate"; pid="$id"; break 2
  done
  sleep 1
done
[ -n "$pid" ] || die "Enemy Within did not initialize Metal. Check Steam or verify the game files. Log: $log"
if [ "$FPS" = 1 ]; then
  trace="$session/metal-hud.log"
  : > "$trace"
  "$ROOT/mtlhud-fps.sh" "$trace" "$pid" >> "$log" 2>&1 & TRACE_PID=$!
  hud_args=(--hidden)
  if [ "$HUD" = 1 ]; then hud_args=(--status "$session/fps-status.txt"); fi
  "$ROOT/bin/fpsbar" "${hud_args[@]}" --csv "$session/fps.csv" "$trace" "$pid" >> "$log" 2>&1 & FPS_PID=$!
  printf 'FPS CSV: %s\n' "$session/fps.csv"
fi
while kill -0 "$pid" 2>/dev/null; do sleep 1; done
/bin/cp "$renderer" "$session/renderer.log"
if [ "$started" = 1 ]; then
  printf 'Closing this session’s Steam client after cloud sync.\n'
  sleep 10
  (cd "$STEAM_DIR" && /usr/bin/timeout 30 "$WINE" "$STEAM" -shutdown) >> "$log" 2>&1 || printf 'Steam is still open. Use Steam → Exit.\n'
fi
