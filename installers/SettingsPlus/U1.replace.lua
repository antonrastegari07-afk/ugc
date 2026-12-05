		cells[i] = { lbl = lbl, grad = grad, edge = edge, opt = opt }
		if opt.icon then   -- 🖼️ [SettingsPlus v1] icône dans le bouton (ex. VIP Gold)
			new("ImageLabel", { BackgroundTransparency = 1, Image = opt.icon, ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(24, 24),
				ZIndex = 5 }, btn)
			pad(lbl, 0, 0, 26, 0)
		end
		btn.Activated:Connect(function()
			if not loaded then return end
			if opt.owned and not opt.owned(player) then
				-- 👑 [SettingsPlus v1] pas le VIP → l'offre VIP s'ouvre par-dessus les Settings
				if opt.offer == "vip" and type(_G.ShowVIPOffer) == "function" then
					task.spawn(pcall, _G.ShowVIPOffer)
				end
				note.Text = opt.locked or "Locked."
