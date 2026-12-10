#!/bin/bash
# Usage : bash installers/tools/build.sh <dossier_extrait> [IdInstalleur]
#   <dossier_extrait> = sortie de rbxl.py (scripts du jeu en .lua)
# Prérequis une fois : (cd installers/tools/lp && npm install)
H="$(cd "$(dirname "$0")" && pwd)"
EX="$1"; shift
export LUAU_CHECK="node $H/lp/check.js" LUAU_GLOBALS="node $H/lp/globals.js"
python3 "$H/../build.py" "$EX" "$@"
