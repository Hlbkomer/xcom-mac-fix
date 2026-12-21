#!/bin/bash
# Shared environment for the private Mach9 prefix. MIT.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# Avoid inherited settings from other Wine installations.
for variable in ${!WINE@} ${!FEX_@} ${!MTL_HUD_@} ${!MTLD3D_@} ${!ROSETTA_X87@}; do
  unset "$variable"
done
export WINEPREFIX="$ROOT/prefix" WINEMSYNC=1 WINEDEBUG=fixme-all
export RUST_LOG='mtld3d::shim=info,mtld3d::d3d9=info,mtld3d::unix=info'
WINE="$ROOT/wine/bin/wine"
WINESERVER="$ROOT/wine/bin/wineserver"
STEAM_DIR="$WINEPREFIX/drive_c/Program Files (x86)/Steam"
STEAM="$STEAM_DIR/Steam.exe"
GAME="$STEAM_DIR/steamapps/common/XCom-Enemy-Unknown/XEW/Binaries/Win32"
APP_ID=200510
