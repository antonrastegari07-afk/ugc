local CONTROL_ORDER = 10
-- [Fixes136] 💀 ÉCRAN DE MORT : les boutons PvP disparaissent (attribut « DeathScreen » posé par
--   PvPRespawnHelper, de la mort jusqu'à la réapparition), puis reviennent EXACTEMENT comme avant.
local DEATH_GUIS = { MobileFireGui = true, MobileReloadGui = true, MobileAimGui = true, MobileViewGui = true,
	MobileInspectGui = true, MobileCursorGui = true, MechanicsGui = true, ExitArenaGui = true,
	PvPJumpGui = true, PvPViewGui = true }
local deathF = {}   -- [ScreenGui] = forcer
local function deathOn() return LP:GetAttribute("DeathScreen") == true end
local function hookDeath(g)
	if deathF[g] or not DEATH_GUIS[g.Name] or not g:IsA("ScreenGui") then return end
	deathF[g] = forcer(g, "Enabled", false)
	if deathOn() then deathF[g](true) end
	g.AncestryChanged:Connect(function() if not g.Parent then deathF[g] = nil end end)
end
LP:GetAttributeChangedSignal("DeathScreen"):Connect(function()
	local on = deathOn()
	for _, f in pairs(deathF) do f(on) end
end)
