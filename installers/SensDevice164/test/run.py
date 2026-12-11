# [SensDevice164] Simule la sensi par appareil avec le VRAI code patché de SettingsUI (vrai Luau).
# Usage : python3 installers/SensDevice164/test/run.py <SettingsUI.lua d'origine>
import os, re, subprocess, sys, tempfile, json
D = os.path.dirname(os.path.abspath(__file__)); I = os.path.join(D, '..')
s = open(sys.argv[1]).read()
for f in sorted(os.listdir(I)):
    if f.endswith('.find.lua') and not f.startswith('04'):
        a = open(os.path.join(I, f)).read(); b = open(os.path.join(I, f.replace('.find', '.replace'))).read()
        assert s.count(a) == 1, f; s = s.replace(a, b)
def cut(start, end):
    i = s.index(start); j = s.index(end, i); return s[i:j]
extra = cut('local EXTRA = {', '\nfor _, cat')
core = cut('local function get(key)', '\nlocal function watch')
push = cut('local function push(key, value)', '\n-- Envoi au serveur')
setv = cut('local setValue\n', '\nlocal function applyPreset')
sd = cut('local function save()', '\n---------------------------------------------------------------------\n-- 🚪')
load = cut('\tlocal wasOpen = panelOpen', '\tlocal derived')
H = open(os.path.join(D, 'harness.luau')).read()
src = H.replace('--@@EXTRA', extra).replace('--@@CORE', core + '\n' + push + '\n' + setv + '\n' + sd).replace('--@@LOAD', load)
t = tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False); t.write(src); t.close()
r = subprocess.run([os.path.join(I, '..', 'tools', 'luau', 'luau'), t.name], capture_output=True, text=True); print(r.stdout, r.stderr); os.remove(t.name)
