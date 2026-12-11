# Simulation de l'animation des pièges (StageLag168) avec le vrai Luau.
# Usage : python3 installers/StageLag168/test/run.py
import os, subprocess, tempfile
D = os.path.dirname(os.path.abspath(__file__))
LUAU = os.path.join(D, '..', '..', 'tools', 'luau', 'luau')
code = open(os.path.join(D, '..', '01_anim.replace.lua')).read()
h = open(os.path.join(D, 'harness.luau')).read().replace('--@@CODE@@', code)
t = tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False); t.write(h); t.close()
r = subprocess.run([LUAU, t.name], capture_output=True, text=True); print(r.stdout, r.stderr); os.remove(t.name)
