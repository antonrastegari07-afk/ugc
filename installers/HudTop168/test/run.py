# Simulation de la mise en page du haut (HudTop168) avec le vrai Luau, sur plusieurs écrans.
# Usage : python3 installers/HudTop168/test/run.py <HudLayout.lua> <HudLayoutClient patché.lua>
import os, subprocess, sys, tempfile
D = os.path.dirname(os.path.abspath(__file__))
LUAU = os.path.join(D, '..', '..', 'tools', 'luau', 'luau')
hl = open(sys.argv[1]).read(); cl = open(sys.argv[2]).read()
base = open(os.path.join(D, 'harness.luau')).read().replace('--@@HL@@', hl).replace('--@@CLIENT@@', cl)
CASES = [  # nom, largeur, hauteur, mobile, barre Roblox (haut), largeur des icônes Roblox
	('iPhone 14 (paysage)', 844, 390, True, 58, 222), ('iPhone SE', 667, 375, True, 58, 200),
	('petit Android', 640, 360, True, 58, 200), ('grand Android', 915, 412, True, 58, 230),
	('écran capture joueur', 805, 365, True, 58, 212), ('iPad', 1024, 768, True, 58, 230),
	('tablette 4:3 petite', 768, 576, True, 58, 220), ('mini 568x320', 568, 320, True, 58, 190),
	('portrait (rare)', 390, 844, True, 58, 180),
	('PC 1920x1080', 1920, 1080, False, 58, 180), ('PC 1366x768', 1366, 768, False, 58, 180),
	('PC fenêtre 1024x600', 1024, 600, False, 58, 180), ('PC fenêtre 800x600', 800, 600, False, 58, 180),
	('console TV 1920x1080', 1920, 1080, False, 58, 180),
]
ok = True
for name, w, h, mob, ins, core in CASES:
	src = base.replace('local VW, VH, MOBILE, INSET, CORE = 844, 390, true, 58, 222',
		f'local VW, VH, MOBILE, INSET, CORE = {w}, {h}, {"true" if mob else "false"}, {ins}, {core}')
	t = tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False); t.write(src); t.close()
	r = subprocess.run([LUAU, t.name], capture_output=True, text=True); os.remove(t.name)
	line = [l for l in r.stdout.splitlines() if l.startswith('RESULT')]
	# portrait : aucune place en haut même avec les boutons ronds → seul cas où il passe juste dessous
	good = bool(line) and 'overlap=false' in line[0] and 'inside=true' in line[0] and ('haut=true' in line[0] or name.startswith('portrait'))
	ok = ok and good
	print(('OK   ' if good else 'FAIL ') + f'{name:24s}', line[0] if line else (r.stdout + r.stderr)[-600:])
print('TOUT OK' if ok else 'ÉCHECS')
