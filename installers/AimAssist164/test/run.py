# Simule AimAssistFN (AimAssist164) avec le vrai Luau.
# Usage : python3 installers/AimAssist164/test/run.py <AimAssistFN.lua>
import os, subprocess, sys, tempfile
D = os.path.dirname(os.path.abspath(__file__))
LUAU = os.path.join(D, '..', '..', 'tools', 'luau', 'luau')
s = open(sys.argv[1]).read(); assert ']=====]' not in s
src = 'local SRC = [=====[' + s + ']=====]\n' + open(os.path.join(D, 'harness.luau')).read() + '\n' + open(os.path.join(D, 'scenario.luau')).read()
t = tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False); t.write(src); t.close()
r = subprocess.run([LUAU, t.name], capture_output=True, text=True); print(r.stdout, r.stderr); os.remove(t.name)
