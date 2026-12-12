--  [Noel179] 🔨 SHOCKWAVE HAMMER — un rebond VALIDÉ PAR LE SERVEUR (attribut joueur « HammerBounceUntil », posé par
--  ShockwaveHammer_Server, impossible à écrire depuis un client) ouvre une tolérance BORNÉE par la vraie trajectoire :
--    • montée permise jusqu'à un plafond = point de départ du rebond + hauteur max d'un rebond (+ marge),
--      tant que le joueur n'a pas retouché le sol (plus haut que ce plafond = FLY_ASCENT, comme avant)
--    • vitesse verticale / horizontale permises = celles du rebond (+ marge), pas plus
--    • le vol stationnaire (FLY_HOVER) et l'état Flying restent TOUJOURS détectés, marteau en main ou pas
--  Sans rebond validé, un joueur qui vole avec le marteau en main est jugé exactement comme les autres.
--  Le serveur du marteau refuse aussi un 2e rebond en l'air avant de retoucher le sol : pas de vol en enchaînant.
local HAM = { cfg = nil, t = -1000 }
local function hammerCfg()
	if HAM.cfg and os.clock() - HAM.t < 30 then return HAM.cfg end
	HAM.t = os.clock()
	local m = ReplicatedStorage:FindFirstChild("HAMMER_CONFIG")
	local ok, c = pcall(function() return m and require(m) end)
	c = (ok and type(c) == "table") and c or {}
	local B = type(c.Bounce) == "table" and c.Bounce or {}
	local PW = type(c.Powers) == "table" and c.Powers or {}
	local P = PW[c.Power or "Moyen"] or PW.Moyen or {}
	local H, F = tonumber(P.Height) or 24, tonumber(P.Forward) or 74
	local maxS = tonumber(B.MaxSpeed) or 112
	local g = math.max(workspace.Gravity, 1)
	local vy = math.min(math.sqrt(2 * g * H), maxS - 1)
	HAM.cfg = {
		rise = math.max(tonumber(B.HopHeight) or 7.5, tonumber(B.AirHop) or 4) + vy * vy / (2 * g) + 8,
		up = vy * 1.2 + 15,
		h = math.min(F, maxS) * 1.15 + 14,
		airMax = 8,      -- s : au-delà, plus aucune tolérance même sans avoir retouché le sol
	}
	return HAM.cfg
end
local function holdsHammer(char)
	for _, t in ipairs(char:GetChildren()) do
		if t:IsA("Tool") and t:GetAttribute("ShockwaveHammer") then return true end
	end
	return false
end
-- renvoie nil (aucune tolérance) ou { ceil, up, h, active }
local function hammerState(player, char, st, pos, onGround, now)
	if onGround then st.hamCeil = nil end
	local u = player:GetAttribute("HammerBounceUntil")
	if type(u) ~= "number" then return nil end
	local c = hammerCfg()
	if u ~= st.hamU then                                   -- nouveau rebond accepté par le serveur
		st.hamU = u
		if holdsHammer(char) then
			local base = math.min(pos.Y, st.lastPos and st.lastPos.Y or pos.Y)
			st.hamCeil = math.max(st.hamCeil or -math.huge, base + c.rise)
			st.hamT = now
		end
	end
	if not st.hamCeil or now - (st.hamT or -1000) > c.airMax then
		st.hamCeil = nil
		return nil
	end
	local active = workspace:GetServerTimeNow() < u
	return { ceil = st.hamCeil, up = c.up, h = c.h, active = active }
end

local function allowedHorizontalSpeed(hum, tools, floorSpeed)
