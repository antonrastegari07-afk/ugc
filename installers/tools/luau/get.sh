#!/bin/bash
# Télécharge le compilateur Luau officiel (Linux) dans ce dossier.
# build.sh l'utilise alors à la place de luaparse : il lit TOUTE la syntaxe Luau (types, if-expressions…).
D="$(cd "$(dirname "$0")" && pwd)"
curl -sSL -o "$D/luau.zip" https://github.com/luau-lang/luau/releases/latest/download/luau-ubuntu.zip && unzip -o -q "$D/luau.zip" -d "$D" && rm -f "$D/luau.zip" && "$D/luau-compile" --help >/dev/null 2>&1; ls "$D"
