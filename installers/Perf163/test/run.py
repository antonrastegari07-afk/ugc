# Lance la simulation de « apparition part obby » (avant / après Perf163) avec le vrai Luau.
# Usage : python3 installers/Perf163/test/run.py <script_avant.lua> <script_apres.lua>
import os, subprocess, sys, tempfile
D = os.path.dirname(os.path.abspath(__file__))
LUAU = os.path.join(D, '..', '..', 'tools', 'luau', 'luau')
h = open(os.path.join(D, 'harness.luau')).read(); sc = open(os.path.join(D, 'scenario.luau')).read()
for tag, src in (('avant', sys.argv[1]), ('après', sys.argv[2])):
    s = open(src).read(); assert ']=====]' not in s
    t = tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False); t.write(h + '\nlocal SRC = [=====[' + s + ']=====]\n' + sc); t.close()
    print('=====', tag); print(subprocess.run([LUAU, t.name], capture_output=True, text=True).stdout); os.remove(t.name)
