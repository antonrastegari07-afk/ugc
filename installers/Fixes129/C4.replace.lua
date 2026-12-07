	if e.auto then
		-- [Fixes129] au-dessus du MILIEU de l'inventaire (avant : à droite, sous le bouton recharger)
		local x, y, hw = hotbarRect()
		local cx, cy
		if x then cx, cy = x + hw / 2, y - 6 * k - h / 2
		else local W, H = viewport(); cx, cy = W / 2, H - 108 * k end
		-- et jamais sous un bouton PvP : si un bouton la touche, elle passe à sa gauche
		for _ = 1, 2 do
			for btn in pairs(managed) do
				local sg = btn.Parent and btn:FindFirstAncestorWhichIsA("LayerCollector")
				if sg and sg.Enabled and btn.Visible and btn.AbsoluteSize.X > 2 then
					local p = btn.AbsolutePosition - refGui.AbsolutePosition
					local bs = btn.AbsoluteSize
					if cx + w / 2 > p.X and cx - w / 2 < p.X + bs.X and cy + h / 2 > p.Y and cy - h / 2 < p.Y + bs.Y then
						cx = p.X - w / 2 - 6 * k
					end
				end
			end
		end
		return cx, cy, w, h
	end