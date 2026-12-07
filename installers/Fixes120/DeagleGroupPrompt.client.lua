-- 🔫 DeagleGroupPrompt — prompt « Join the group » sur le Deagle exposé dans les maps PvP   [Fixes120]
-- LocalScript (StarterPlayer ▸ StarterPlayerScripts). 100 % LOCAL : rien côté serveur.
-- • Surveille SEULEMENT le dossier Workspace ▸ CurrentMap (là où PVPMapManager pose la map),
--   et seulement ses enfants directs → aucun coût pendant les combats (balles, effets…).
-- • Ajoute un ProximityPrompt sur la pièce « DeagleShow » : E → fenêtre officielle Roblox
--   « rejoindre le groupe » (GroupService:PromptJoinAsync, comme ton panneau « Text Board »).
-- • Déjà dans le groupe → le script s'arrête tout de suite (0 écouteur). Rejoint → tout est retiré.
-- 👉 Réglages : GROUP_ID, SHOW_NAME, textes du prompt.

local GROUP_ID  = 684717971
local SHOW_NAME = "DeagleShow"
local ACTION    = "Join the group"
local OBJECT    = "+10% points & Deagle"

local Players      = game:GetService("Players")
local GroupService = game:GetService("GroupService")
local LP = Players.LocalPlayer

local function isInGroup()
	local ok, r = pcall(function() return LP:IsInGroup(GROUP_ID) end)
	return ok and r == true
end
if isInGroup() then return end

local prompts, conns = {}, {}
local done = false

local function stopAll()
	done = true
	for _, c in ipairs(conns) do c:Disconnect() end
	table.clear(conns)
	for _, p in ipairs(prompts) do if p.Parent then p:Destroy() end end
	table.clear(prompts)
end

local function addPrompt(part)
	if done or not part:IsA("BasePart") or part:FindFirstChild("GroupJoinPrompt") then return end
	local pp = Instance.new("ProximityPrompt")
	pp.Name = "GroupJoinPrompt"
	pp.ActionText = ACTION
	pp.ObjectText = OBJECT
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 12
	pp.RequiresLineOfSight = false
	pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.Parent = part
	table.insert(prompts, pp)
	pp.Triggered:Connect(function()
		local ok, err = pcall(function() GroupService:PromptJoinAsync(GROUP_ID) end)
		if not ok then warn("[DeagleGroupPrompt] " .. tostring(err)) return end
		task.wait(1)
		if isInGroup() then stopAll() end
	end)
end

local function watchMap(map)
	local d = map:FindFirstChild(SHOW_NAME)
	if d then addPrompt(d) end
	-- map qui arrive en morceaux (streaming) : on écoute ses enfants directs seulement
	table.insert(conns, map.ChildAdded:Connect(function(c)
		if c.Name == SHOW_NAME then task.defer(addPrompt, c) end
	end))
end

task.spawn(function()
	local live = workspace:WaitForChild("CurrentMap", 60)
	if not live or done then return end
	for _, m in ipairs(live:GetChildren()) do watchMap(m) end
	table.insert(conns, live.ChildAdded:Connect(watchMap))
end)
