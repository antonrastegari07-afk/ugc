#!/usr/bin/env python3
# Compare les variables globales inconnues avant/après la modification (luau-analyze).
# Échec si le script modifié utilise une globale qui n'existait pas avant (faute de frappe, variable oubliée…).
import os, re, subprocess, sys
D = os.path.dirname(os.path.abspath(__file__))
def unknown(p):
    if not p or not os.path.exists(p) or os.path.getsize(p) == 0:
        return set()
    r = subprocess.run([os.path.join(D, 'luau-analyze'), p], capture_output=True, text=True)
    return set(re.findall(r"Unknown global '([^']+)'", r.stdout + r.stderr))
orig, patched = sys.argv[1], sys.argv[2]
ROBLOX = set('''game workspace script plugin Instance Vector3 Vector2 CFrame Color3 UDim UDim2 Enum TweenInfo task typeof tick time
wait delay spawn warn print error require shared _G Ray RaycastParams OverlapParams NumberSequence NumberSequenceKeypoint
ColorSequence ColorSequenceKeypoint NumberRange Rect Region3 BrickColor PhysicalProperties Random DateTime Font PathWaypoint
Faces Axes SharedTable settings UserSettings elapsedTime version Vector3int16 Region3int16 Content stats Stats'''.split())
new = unknown(patched) - unknown(orig) - ROBLOX
if new:
    print('nouvelles globales inconnues :', ', '.join(sorted(new)))
    sys.exit(1)
