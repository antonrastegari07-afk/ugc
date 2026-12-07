-- [Fixes120] 👀 vue lock SANS arme : le perso CLIGNOTAIT (la caméra de Roblox le recachait
--   pendant que ce script le réaffichait). On le réaffiche à chaque image JUSTE APRÈS la caméra
--   de Roblox → plus de clignotement. OPTIMISÉ : la boucle n'existe QUE dans ce mode (branchée /
--   débranchée automatiquement), liste des pièces gardée en mémoire, rien n'est écrit si déjà visible.
local forceShow = false
local showOn = false
local showList, showChar, showConn = {}, nil, nil
local function showFrame()
	local char = player.Character
	if not char then return end
	if char ~= showChar then
		showChar = char
		table.clear(showList)
		if showConn then showConn:Disconnect() end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then table.insert(showList, d) end
		end
		showConn = char.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") or d:IsA("Decal") then table.insert(showList, d) end
		end)
	end
	for _, d in ipairs(showList) do
		if d.LocalTransparencyModifier > 0 then d.LocalTransparencyModifier = 0 end
	end
end
local function setShow(v)
	forceShow = v
	if v == showOn then return end
	showOn = v
	if v then
		RunService:BindToRenderStep("ArenaViewKeeperShow", Enum.RenderPriority.Camera.Value + 5, showFrame)
	else
		RunService:UnbindFromRenderStep("ArenaViewKeeperShow")
		if showConn then showConn:Disconnect(); showConn = nil end
		showChar = nil
		table.clear(showList)
	end
end

local function step(dt)
