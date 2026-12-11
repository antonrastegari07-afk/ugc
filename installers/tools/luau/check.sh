#!/bin/bash
# Vérifie la syntaxe avec le vrai compilateur Luau. Sortie 1 si un fichier ne compile pas.
D="$(cd "$(dirname "$0")" && pwd)"; bad=0
for f in "$@"; do "$D/luau-compile" --null "$f" >/dev/null 2>"$D/.err" || { bad=1; echo "FAIL $f"; cat "$D/.err"; }; done
rm -f "$D/.err"; exit $bad
