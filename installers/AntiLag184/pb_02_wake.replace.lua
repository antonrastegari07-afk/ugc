	r.gui, r.text, r.coin, r.boost, r.crown = billboard, textPoints, coinLabel, textBoost, crownLabel
	-- [AntiLag184] réaffiché → texte à jour tout de suite
	billboard:GetPropertyChangedSignal("Enabled"):Connect(function()
		if billboard.Enabled and r.alDirty and r.gui == billboard then
			r.alDirty = false
			updatePoints(player, r)
		end
	end)
