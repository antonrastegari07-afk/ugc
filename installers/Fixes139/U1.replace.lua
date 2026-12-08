-- [Fixes139] 👤 1re PERSONNE SANS ARME (et avec la FAUX, qui n'est pas une arme du WeaponSystem,
--   donc c'est ce script qui tient la caméra) : on voyait l'intérieur de la tête et les accessoires.
--   Avant, chaque pièce n'était cachée qu'UNE fois. Quand la caméra de Roblox la remettait visible
--   (accessoires qui arrivent au respawn, outil mis en main…), elle le restait.
--   Maintenant : liste gardée à jour (DescendantAdded, plus de GetDescendants à chaque image) et on
--   RE-CACHE à chaque image, JUSTE APRÈS la caméra de Roblox (seulement ce qui a été réaffiché).
--   L'outil en main (la faux) n'est PAS caché : il reste visible devant toi.
--   La boucle n'existe que pendant la 1re personne (branchée / débranchée automatiquement).
local HIDE_BIND = "ArenaViewKeeperHide"
local hideOn, hideChar, hideConn = false, nil, nil
local function hideable(d)
	return (d:IsA("BasePart") or d:IsA("Decal")) and d:FindFirstAncestorWhichIsA("Tool") == nil
end
local function hideFrame()
	local char = hideChar
	if not char then return end
	for d, v in pairs(hiddenParts) do
		if d.Parent == nil then
			hiddenParts[d] = nil
		elseif not d:IsDescendantOf(char) or d:FindFirstAncestorWhichIsA("Tool") then
			d.LocalTransparencyModifier = v     -- sorti du perso (ou devenu un outil) : on le rend
			hiddenParts[d] = nil
		elseif d.LocalTransparencyModifier ~= 1 then
			d.LocalTransparencyModifier = 1
		end
	end
end
local function setHidden(char, on)
	if on and char then
		if hideChar ~= char then
			for d, v in pairs(hiddenParts) do
				if d.Parent then d.LocalTransparencyModifier = v end
			end
			table.clear(hiddenParts)
			if hideConn then hideConn:Disconnect() end
			hideChar = char
			for _, d in ipairs(char:GetDescendants()) do
				if hideable(d) then hiddenParts[d] = d.LocalTransparencyModifier end
			end
			hideConn = char.DescendantAdded:Connect(function(d)
				if hideable(d) and hiddenParts[d] == nil then hiddenParts[d] = d.LocalTransparencyModifier end
			end)
		end
		if not hideOn then
			hideOn = true
			RunService:BindToRenderStep(HIDE_BIND, Enum.RenderPriority.Camera.Value + 5, hideFrame)
		end
		hideFrame()
	elseif not on then
		if hideOn then
			hideOn = false
			RunService:UnbindFromRenderStep(HIDE_BIND)
		end
		if hideConn then hideConn:Disconnect(); hideConn = nil end
		hideChar = nil
		for d, v in pairs(hiddenParts) do
			if d.Parent then d.LocalTransparencyModifier = v end
		end
		table.clear(hiddenParts)
	end
end
