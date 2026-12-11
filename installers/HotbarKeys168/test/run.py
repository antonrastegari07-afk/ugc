# Simulation des chiffres / badges LB-RB (HotbarKeys168) avec le vrai Luau, code exact de 01_hk.replace.lua.
# Usage : python3 installers/HotbarKeys168/test/run.py
import os, subprocess, tempfile
D = os.path.dirname(os.path.abspath(__file__))
LUAU = os.path.join(D, '..', '..', 'tools', 'luau', 'luau')
hk = open(os.path.join(D, '..', '01_hk.replace.lua')).read()
hk = hk[:hk.rindex('local function createSlotUI')]
h = open(os.path.join(D, 'harness.luau')).read().replace('--@@HK@@', hk)
t = tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False); t.write(h); t.close()
r = subprocess.run([LUAU, t.name], capture_output=True, text=True); print(r.stdout, r.stderr); os.remove(t.name)
