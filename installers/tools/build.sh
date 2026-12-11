#!/bin/bash
# Usage : bash installers/tools/build.sh <dossier_extrait> [IdInstalleur]
#   <dossier_extrait> = sortie de rbxl.py (scripts du jeu en .lua)
# Vérification : le vrai compilateur Luau s'il est là (bash installers/tools/luau/get.sh, une fois),
#   sinon luaparse (cd installers/tools/lp && npm install) qui ne lit pas toute la syntaxe Luau.
H="$(cd "$(dirname "$0")" && pwd)"
EX="$1"; shift
if [ -x "$H/luau/luau-compile" ] && [ -x "$H/luau/luau-analyze" ]; then
  export LUAU_CHECK="bash $H/luau/check.sh" LUAU_GLOBALS="python3 $H/luau/globals.py"
else
  export LUAU_CHECK="node $H/lp/check.js" LUAU_GLOBALS="node $H/lp/globals.js"
fi
python3 "$H/../build.py" "$EX" "$@"
