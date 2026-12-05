		-- ⭐ [MultiReg v5] la liste des favoris est FERMÉE par défaut : un bouton « MES FAVORIS (n) » l'ouvre
		--    (elle ne s'affiche plus directement au milieu des profils)
		local favWrap = Instance.new("Frame")
		favWrap.Size = UDim2.new(1, 0, 0, IS_MOBILE and 38 or 44)
		favWrap.BackgroundTransparency = 1
		favWrap.LayoutOrder = order
		favWrap.ZIndex = 11
		favWrap.Parent = body
		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, 0, 0, 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		holder.BackgroundTransparency = 1
		holder.LayoutOrder = order + 1
		holder.ZIndex = 11
		holder.Visible = economy.favOpen == true
		holder.Parent = body
		local toggleBtn = actionButton(favWrap, { color = C.BG_DARK, strokeColor = GOLD, text = "⭐ MES FAVORIS",
			textSize = IS_MOBILE and 13 or 15, radius = 10, zIndex = 12 })
		local function paintToggle()
			if not toggleBtn.Parent then return end
			local n = F.list and #F.list
			toggleBtn.Text = "⭐ MES FAVORIS" .. (n and ("  (" .. n .. ")") or "")
				.. (holder.Visible and "     ▲ fermer" or "     ▼ ouvrir la liste")
		end
		local fill
		toggleBtn.MouseButton1Click:Connect(function()
			holder.Visible = not holder.Visible
			economy.favOpen = holder.Visible   -- reste ouvert / fermé la prochaine fois
			if holder.Visible then
				fill()
			else
				for _, c in ipairs(holder:GetChildren()) do
					if not c:IsA("UIListLayout") then c:Destroy() end
				end
			end
			paintToggle()
		end)
		Fav.ensure(paintToggle)   -- le nombre de favoris s'affiche même liste fermée
