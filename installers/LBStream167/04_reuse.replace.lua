		for _, b in ipairs(ctx.boards) do
			if b.part == part then return end
		end

		-- [LBStream167] même tableau revenu (streaming, nouvelle map) : on rebranche la copie rangée
		local pk = ctx.parked[part.Name]
		if not pk and INTERACTIVE then
			-- ancienne pièce partie il y a moins d'1 s (pas encore rangée par la boucle) : reprise directe
			for i, ob in ipairs(ctx.boards) do
				if ob.part and ob.part.Name == part.Name and not ob.part:IsDescendantOf(Workspace)
					and ob.surfaceGui and ob.surfaceGui ~= ob.src and ob.surfaceGui.Parent and ob.scroll and ob.scroll.Parent then
					table.remove(ctx.boards, i)
					ctx.parked[part.Name] = ob
					pk = ob
					break
				end
			end
		end
		if pk and INTERACTIVE and pk.surfaceGui and pk.surfaceGui.Parent and pk.scroll and pk.scroll.Parent then
			ctx.parked[part.Name] = nil
			local psg = pk.surfaceGui
			psg.Face             = src.Face
			psg.SizingMode       = src.SizingMode
			psg.PixelsPerStud    = src.PixelsPerStud
			psg.AlwaysOnTop      = src.AlwaysOnTop
			psg.ZOffset          = src.ZOffset
			psg.MaxDistance      = src.MaxDistance
			psg.ClipsDescendants = src.ClipsDescendants
			psg.CanvasSize       = Vector2.new(1920, 1080)
			psg.Adornee          = part
			psg.Enabled          = true
			src.Enabled          = false
			pk.part, pk.src, pk.parkedAt = part, src, nil
			table.insert(ctx.boards, pk)
			if ctx.data then
				if pk.loader then pk.loader:Destroy(); pk.loader = nil end
				if MODERN or TABS then renderBoard(pk) else pk.view:render(ctx.data) end
			end
			return
		end

		local sg = src