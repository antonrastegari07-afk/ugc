local lbParked = {}   -- [LBStream167] tableaux rangés (éteints) quand leur pièce sort du streaming, par nom
local function initBoard(part)
	local src = part:FindFirstChildOfClass("SurfaceGui")
	if not src then return end
	for _, b in ipairs(boards) do
		if b.part == part then return end
	end
	-- [LBStream167] même tableau revenu : on rebranche la copie rangée (pas de reconstruction)
	local pk = lbParked[part.Name]
	if not pk then   -- ancienne pièce partie depuis moins de 5 s (pas encore rangée) : reprise directe
		for i, ob in ipairs(boards) do
			if ob.part.Name == part.Name and not ob.part:IsDescendantOf(Workspace)
				and ob.surfaceGui.Parent and ob.scroll.Parent and ob.billboard.Parent then
				table.remove(boards, i)
				lbParked[part.Name] = ob
				pk = ob
				break
			end
		end
	end
	if pk and pk.surfaceGui.Parent and pk.scroll.Parent and pk.billboard.Parent then
		lbParked[part.Name] = nil
		local psg = pk.surfaceGui
		psg.Face             = src.Face
		psg.SizingMode       = src.SizingMode
		psg.PixelsPerStud    = src.PixelsPerStud
		psg.AlwaysOnTop      = src.AlwaysOnTop
		psg.ZOffset          = src.ZOffset
		psg.MaxDistance      = src.MaxDistance
		psg.ClipsDescendants = src.ClipsDescendants
		psg.Adornee          = part
		psg.Enabled          = true
		src.Enabled          = false
		pk.billboard.Adornee = part
		pk.billboard.Enabled = true
		pk.part, pk.src, pk.parkedAt = part, src, nil
		table.insert(boards, pk)
		if loaded then pk.view:sync(feed) end
		return
	end
