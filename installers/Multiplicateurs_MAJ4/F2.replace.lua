	-- ⭐ [MultiReg v4] Les favoris sont maintenant une SECTION de « 👤 PLAYER PROFILE »
	--    (sous la recherche, au-dessus des joueurs en ligne). Plus de bouton séparé sur l'accueil.
	economy.FavSection = function(body, order, reopen)
		sectionLabel(body, order, "⭐ FAVORIS (toucher = profil · ✖ = retirer)")
		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, 0, 0, 0)
		holder.AutomaticSize = Enum.AutomaticSize.Y
		holder.BackgroundTransparency = 1
		holder.LayoutOrder = order + 1
		holder.ZIndex = 11
		holder.Parent = body
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, IS_MOBILE and 6 or 9)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = holder
		local function msg(t, col)
			local f = Instance.new("Frame")
			f.Size = UDim2.new(1, 0, 0, IS_MOBILE and 44 or 50) ; f.BackgroundColor3 = C.BG_DARK ; f.BorderSizePixel = 0
			f.LayoutOrder = 1 ; f.ZIndex = 11 ; f.Parent = holder
			corner(f, 10)
			label(f, { text = t, size = UDim2.new(1, -16, 1, 0), position = UDim2.new(0, 8, 0, 0), color = col,
				textSize = IS_MOBILE and 11 or 13, wrapped = true, zIndex = 12 })
		end
		local fill
		fill = function()
			if not holder.Parent then return end
			for _, c in ipairs(holder:GetChildren()) do
				if not c:IsA("UIListLayout") then c:Destroy() end
			end
			if not F.list then
				if F.err then msg("⚠️ " .. F.err, C.ORANGE) ; F.err = nil return end   -- erreur : affichée une fois, pas de boucle
				msg("Chargement des favoris…", C.TEXT_GREY)
				Fav.ensure(fill)
				return
			end
			if #F.list == 0 then
				msg("Aucun favori. Ouvre le profil d'un joueur et touche « ☆ Ajouter aux favoris ».", C.TEXT_DIM)
				return
			end
			local lightRow = economy.MR_lightRow
			for i, e in ipairs(F.list) do
				local online = game:GetService("Players"):GetPlayerByUserId(tonumber(e.u) or 0) ~= nil
				local row = lightRow(holder, i, e.u, tostring(e.d or e.n or e.u),
					"@" .. tostring(e.n or e.u) .. "  ·  ajouté le " .. os.date("%d/%m/%Y", tonumber(e.at) or 0),
					online and "🟢 sur ce serveur" or "", online and C.GREEN_DARK or C.BG_DARK, GOLD,
					function() openProfileDetail(tostring(e.u), reopen) end)
				local x = Instance.new("TextButton")
				x.AnchorPoint = Vector2.new(1, 0.5)
				x.Position = UDim2.new(1, -(IS_MOBILE and 112 or 154), 0.5, 0)
				x.Size = UDim2.new(0, IS_MOBILE and 28 or 32, 0, IS_MOBILE and 28 or 32)
				x.BackgroundColor3 = C.RED_DARK
				x.BorderSizePixel = 0
				x.Font = FONT
				x.Text = "✖"
				x.TextColor3 = C.TEXT_WHITE
				x.TextSize = IS_MOBILE and 12 or 14
				x.ZIndex = 14
				x.Parent = row
				corner(x, 8)
				x.Activated:Connect(function()
					Fav.toggle(e.u, e.n, e.d, function(ok, m) toast(m, ok) ; fill() end)
				end)
			end
		end
		fill()
	end
