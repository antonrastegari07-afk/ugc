-- [Fixes120] 🏃 mouvements du WeaponController (saut, atterrissage, strafe) → décalage d'un bras.
--   Exactement la même formule que les autres armes (Extra.mvOf) : vecteur en axes du monde ramené
--   dans le repère de « ref », bascule (bras R / L) et roulis de strafe. k = intensité (0 → 1).
local function motionCF(ref, mo, side, k)
	if not (mo and mo.w and ref and ref.Parent) or k <= 0.001 then return CFrame.identity end
	local t = ref.CFrame:VectorToObjectSpace(mo.w) * k
	local tilt = ((side == "R") and (mo.r or 0) or (mo.l or 0)) * k
	return CFrame.new(t) * CFrame.Angles(tilt, 0, (mo.z or 0) * k)
end
-- même décalage posé sur un Motor6D, pivot sur l'articulation (C0 de base gardé à part)
local function applyMotion(motor, baseC0, m)
	if not (motor and motor.Parent) then return end
	local p = baseC0.Position
	local c0 = (CFrame.new(p) * m * CFrame.new(-p)):Inverse() * baseC0
	if motor.C0 ~= c0 then motor.C0 = c0 end
end

function GA.new(tool, ctx)
