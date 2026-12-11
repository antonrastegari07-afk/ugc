local ctxM = {vm = nil, aiming = false, gamepad = false}
-- 1) cible immobile, viseur à côté, le joueur ne touche à rien → la vue ne bouge PAS toute seule
reset(v3(0,4,-30)); aimAt(v3(2.5,4,-30))
local e0 = angErr(); for i = 1, 60 do step(1/60, ctxM) end
check("immobile sans toucher : pas d'aimbot", math.abs(angErr() - e0) < 0.01, string.format("%.2f° → %.2f°", e0, angErr()))
-- 2) friction : viseur sur le torse → la vue ralentit ; loin du corps → normal
reset(v3(0,4,-30)); aimAt(v3(0.5,4,-30)); step(1/60, ctxM); local f = AA.Friction()
check("ralentissement près du corps", f < 1 and f > 0.5, string.format("x%.2f", f))
reset(v3(0,4,-30)); aimAt(v3(8,4,-30)); step(1/60, ctxM)
check("pas de ralentissement à 15°", AA.Friction() == 1)
-- 3) suivi : l'ennemi court sur le côté (16 studs/s à 30 studs), viseur sur lui au départ
local function strafe(ctx, track)
	reset(v3(0,4,-30)); aimAt(v3(0,4,-30))
	for i = 1, 30 do
		local p = enemyChar.torso.Position + v3(16/60, 0, 0); enemyChar.torso.Position = p; enemyChar.head.Position = p + v3(0,1.5,0)
		if track then step(1/60, ctx) else CLOCK += 1/60 end
	end
	return angErr()
end
local noA, withA = strafe(ctxM, false), strafe(ctxM, true)
check("suivi mobile : l'écart grandit ~2× moins vite", withA < noA * 0.6 and withA > noA * 0.25, string.format("sans %.2f° / avec %.2f°", noA, withA))
local padA = strafe({aiming = false, gamepad = true}, true)
check("suivi manette un peu plus faible que mobile", padA > withA and padA < noA, string.format("%.2f°", padA))
-- 4) loin (250 studs) → aucune aide
reset(v3(0,4,-250)); aimAt(v3(3,4,-250)); for i = 1, 30 do step(1/60, ctxM) end; local f2 = AA.Friction()
check("au-delà de 220 studs : rien", f2 == 1)
-- 5) aimant de visée : début de visée près de l'ennemi → glisse vers le torse en 0,15 s, ~60 %
reset(v3(0,4,-50)); aimAt(v3(3,4,-50)); local a0 = angErr()
local ctxA = {aiming = true, gamepad = false}
for i = 1, 6 do step(1/60, ctxA) end; local amid = angErr()
for i = 1, 12 do step(1/60, ctxA) end; local a1 = angErr()
check("aimant de visée ≈ 60 % de l'écart en 0,15 s", a1 < a0 * 0.5 and a1 > a0 * 0.3 and amid > a1, string.format("%.2f° → %.2f° → %.2f°", a0, amid, a1))
-- 6) re-viser tout de suite (spam) → pas de 2e aimant avant 0,5 s
aimAt(v3(3,4,-50)); step(1/60, ctxM); local b0 = angErr(); for i = 1, 12 do step(1/60, ctxA) end
check("spam de visée : pas de 2e aimant (attente 0,5 s)", math.abs(angErr() - b0) < 0.05, string.format("%.2f° → %.2f°", b0, angErr()))
-- 7) mur entre les deux → rien
reset(v3(0,4,-30)); WALL = true; aimAt(v3(1,4,-30)); step(1/60, ctxM)
check("derrière un mur : rien", AA.Friction() == 1); WALL = false
-- 8) téléportation / respawn de l'ennemi → la vue ne saute pas
reset(v3(0,4,-30)); aimAt(v3(0,4,-30)); step(1/60, ctxM)
enemyChar.torso.Position = v3(6,4,-25); enemyChar.head.Position = v3(6,5.5,-25)
local y0 = yaw; step(1/60, ctxM)
check("téléportation : pas de saut de vue", math.abs(math.deg(yaw - y0)) < 0.5, string.format("%.2f°", math.deg(yaw - y0)))
-- 9) toujours vers le TORSE : en bougeant, viseur sur la tête → redescend vers le torse, pas l'inverse
reset(v3(0,4,-30)); aimAt(v3(0,5.6,-30)); me.hum.MoveDirection = v3(1,0,0)
local p0 = pitch; for i = 1, 30 do step(1/60, ctxM) end
check("aimant léger vers le torse (jamais la tête)", pitch < p0, string.format("pitch %.2f° → %.2f°", math.deg(p0), math.deg(pitch)))
-- 10) aimant léger : doux (pas un snap) — en 0,5 s en bougeant il reste de l'écart
reset(v3(0,4,-30)); aimAt(v3(2.6,4,-30)); me.hum.MoveDirection = v3(1,0,0); local c0 = angErr()
for i = 1, 30 do step(1/60, ctxM) end
check("aimant léger doux (pas de snap)", angErr() < c0 and angErr() > c0 * 0.4, string.format("%.2f° → %.2f°", c0, angErr()))
-- 11) le perso est mort → rien
reset(v3(0,4,-30)); enemyChar.hum.Health = 0; aimAt(v3(0.5,4,-30)); step(1/60, ctxM)
check("ennemi mort : rien", AA.Friction() == 1); enemyChar.hum.Health = 100
-- 12) coéquipier (règle IsEnemyPlayer fournie) → rien
reset(v3(0,4,-30)); aimAt(v3(0.5,4,-30)); step(1/60, {isEnemyPlayer = function() return false end})
check("coéquipier : rien", AA.Friction() == 1)
print(string.format("== %d PASS / %d FAIL", PASS, FAIL))
