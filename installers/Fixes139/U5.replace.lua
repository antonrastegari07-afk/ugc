-- [Fixes139] 🔋 VRAIE ÉCONOMIE : le monde 3D était DÉJÀ coupé (Set3dRenderingEnabled), mais TOUTES les
--   autres interfaces du jeu (HUD, boutons, inventaire, chat et liste des joueurs de Roblox…) étaient
--   encore dessinées et animées DERRIÈRE l'écran AFK, à chaque image. Elles sont maintenant ÉTEINTES
--   pendant l'AFK, puis remises EXACTEMENT comme avant au réveil. Si le jeu allume une interface
--   pendant l'AFK, c'est retenu : elle sera allumée au réveil.
local KEEP_GUIS = { AFKPowerSaverScreen = true, TouchGui = true }
local held, heldConns, coreOff = {}, {}, {}
local CORE_TYPES = { Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.EmotesMenu }
local StarterGui = game:GetService("StarterGui")
local function holdGuis(pg)
	if not pg then return end
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= gui and not KEEP_GUIS[g.Name] and held[g] == nil and not hiddenGuis[g] then
			held[g] = g.Enabled
			if g.Enabled then g.Enabled = false end
			table.insert(heldConns, g:GetPropertyChangedSignal("Enabled"):Connect(function()
				if held[g] ~= nil and g.Enabled then
					held[g] = true          -- le jeu veut l'afficher : ce sera fait au réveil
					g.Enabled = false
				end
			end))
		end
	end
	for _, t in ipairs(CORE_TYPES) do
		local ok, on = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, t)
		if ok and on and pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, false) then coreOff[t] = true end
	end
end
local function releaseGuis()
	for _, c in ipairs(heldConns) do c:Disconnect() end
	heldConns = {}
	for g, was in pairs(held) do
		if g.Parent and g.Enabled ~= was then g.Enabled = was end
	end
	held = {}
	for t in pairs(coreOff) do pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, true) end
	coreOff = {}
end

local lastTick = 0
local function enterStage2()
