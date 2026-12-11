# Simulation du rangement / de la reprise des tableaux (LBStream167) avec le vrai Luau.
# Usage : python3 installers/LBStream167/test/run.py
# Le code testé est EXACTEMENT celui des fichiers 03_park.replace.lua et 04_reuse.replace.lua.
import os, subprocess, tempfile
D = os.path.dirname(os.path.abspath(__file__)); I = os.path.join(D, '..')
LUAU = os.path.join(D, '..', '..', 'tools', 'luau', 'luau')
park = open(os.path.join(I, '03_park.replace.lua')).read()
reuse = open(os.path.join(I, '04_reuse.replace.lua')).read()
reuse = reuse[:reuse.rindex('local sg = src')]
h = open(os.path.join(D, 'harness.luau')).read()
h = h.replace('--@@REUSE@@', reuse).replace('--@@PARK@@', park)
t = tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False); t.write(h); t.close()
r = subprocess.run([LUAU, t.name], capture_output=True, text=True); print(r.stdout, r.stderr); os.remove(t.name)
