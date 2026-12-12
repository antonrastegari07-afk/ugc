-- [Noel179] 🔨 le Shockwave Hammer reste en PvP comme la faux (HAMMER_CONFIG ▸ KeepInPvP, vrai par défaut).
--   Avant : l'arène le mettait de côté, le serveur du marteau le redonnait aussitôt, l'arène le reprenait…
--   (le marteau « disparaissait » et des copies revenaient à la sortie). Avec KeepInPvP = false, l'arène
--   le met de côté et le rend à la sortie, et le serveur du marteau ne le redonne pas pendant le PvP.
local hammerPvP = { t = -1000, keep = true }
local function hammerKeptInPvP()
	if os.clock() - hammerPvP.t > 30 then
		hammerPvP.t = os.clock()
		local m = game:GetService("ReplicatedStorage"):FindFirstChild("HAMMER_CONFIG")
		local ok, c = pcall(function() return m and require(m) end)
		hammerPvP.keep = not (ok and type(c) == "table" and c.KeepInPvP == false)
	end
	return hammerPvP.keep
end
local function isArenaTool(t)
	if t:GetAttribute("ShockwaveHammer") == true and hammerKeptInPvP() then return true end   -- [Noel179]
	return t:GetAttribute("ArenaWeapon") == true or t:GetAttribute("JackScythe") ~= nil
