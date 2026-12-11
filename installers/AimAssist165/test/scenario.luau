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
check("suivi mobile : l'écart grandit nettement moins vite (pas collé)", withA < noA * 0.8 and withA > noA * 0.25, string.format("sans %.2f° / avec %.2f°", noA, withA))
local padA = strafe({aiming = false, gamepad = true}, true)
check("suivi manette un peu plus faible que mobile", padA > withA and padA < noA, string.format("%.2f°", padA))
-- 4) loin (160 studs) → aucune aide  [AimAssist165] (avant : 220)
reset(v3(0,4,-160)); aimAt(v3(2,4,-160)); for i = 1, 30 do step(1/60, ctxM) end; local f2 = AA.Friction()
check("au-delà de 150 studs : rien", f2 == 1)
-- 4b) [AimAssist165] plus c'est loin, moins c'est fort : suivi à 85 studs ≈ 25 % de celui à 20 studs
local function trackGain(D)
	reset(v3(0,4,-D)); aimAt(v3(0,4,-D)); local y0 = yaw
	for i = 1, 30 do
		local p = enemyChar.torso.Position + v3(D/30/60*2, 0, 0); enemyChar.torso.Position = p; enemyChar.head.Position = p + v3(0,1.5,0)
		step(1/60, ctxM)
	end
	return math.abs(yaw - y0)
end
local g20, g85, g140 = trackGain(20), trackGain(85), trackGain(140)
check("suivi : fort de près, faible à 85 studs, presque rien à 140", g85 < g20 * 0.4 and g140 < g85 * 0.2, string.format("%.3f / %.3f / %.4f", g20, g85, g140))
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
-- 9) [AimAssist165] viseur SUR la tête : l'aide ne le tire PAS vers le torse (headshot possible)
reset(v3(0,4,-30)); aimAt(v3(0,5.6,-30)); me.hum.MoveDirection = v3(1,0,0)
local p0 = pitch; for i = 1, 30 do step(1/60, ctxM) end
check("viseur sur la tête : reste sur la tête", math.abs(pitch - p0) < 1e-6, string.format("pitch %.2f° → %.2f°", math.deg(p0), math.deg(pitch)))
-- 9b) juste au-dessus de la tête (hors tête) : l'aimant léger ramène vers le TORSE, jamais vers la tête
reset(v3(0,4,-30)); aimAt(v3(0,7.2,-30)); me.hum.MoveDirection = v3(1,0,0)
local p1 = pitch; for i = 1, 30 do step(1/60, ctxM) end
check("hors tête : aimant vers le torse", pitch < p1, string.format("pitch %.2f° → %.2f°", math.deg(p1), math.deg(pitch)))
-- 9c) viser en étant sur la tête : pas d'aimant de visée vers le torse
reset(v3(0,4,-40)); aimAt(v3(0.2,5.5,-40)); local p2 = pitch
for i = 1, 12 do step(1/60, {aiming = true, gamepad = false}) end
check("visée sur la tête : pas tiré vers le torse", math.abs(pitch - p2) < 1e-6, string.format("pitch %.2f° → %.2f°", math.deg(p2), math.deg(pitch)))
-- 9d) la tête bouge (ennemi qui court) : le suivi garde le viseur près de la tête
reset(v3(0,4,-30)); aimAt(v3(0,5.5,-30))
for i = 1, 30 do
	local p = enemyChar.torso.Position + v3(8/60, 0, 0); enemyChar.torso.Position = p; enemyChar.head.Position = p + v3(0,1.5,0)
	step(1/60, ctxM)
end
local hoff = (enemyChar.head.Position - camPos).Unit
local herr = math.deg(math.acos(math.clamp(look():Dot(hoff), -1, 1)))
local hbase = math.deg(math.atan(4 / 30))   -- sans aide : 4 studs de décalage à 30 studs
check("suivi sur la tête : aide (sans coller ni redescendre)", herr < hbase * 0.7 and herr > hbase * 0.25 and pitch > 0, string.format("%.2f° (sans aide %.2f°)", herr, hbase))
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
