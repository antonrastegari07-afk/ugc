		box.TextTruncate = Enum.TextTruncate.AtEnd
		box.ClipsDescendants = true
		box.ClearTextOnFocus = false
		box.ZIndex = 12 ; box.Parent = f
		corner(box, 8) ; stroke(box, C.BORDER_SUBTLE, 1)
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 9) ; p.PaddingRight = UDim.new(0, 9)
		p.Parent = box

		-- [AdminText169] ✍️ CASE QUI GRANDIT : pour les textes longs (messages, annonces),
		--   le texte passe à la ligne et la case s'agrandit pendant que tu écris, pour
		--   que tout le message reste visible (avant : coupé à droite, illisible sur PC).
		--   Recalcul seulement quand le texte ou la largeur change : aucune boucle.
		if (tonumber(maxLen) or 0) > 40 then
			local TS = game:GetService("TextService")
			box.TextTruncate = Enum.TextTruncate.None
			box.TextWrapped = true
			p.PaddingTop = UDim.new(0, 7) ; p.PaddingBottom = UDim.new(0, 7)
			local function fit()
				local w = box.AbsoluteSize.X - 18
				if w < 20 then return end
				local t = (box.Text ~= "") and box.Text or box.PlaceholderText
				local ok, sz = pcall(TS.GetTextSize, TS, t .. " ", box.TextSize, box.Font,
					Vector2.new(w, 100000))
				local need = ok and (math.ceil(sz.Y) + 14) or h
				local nh = math.clamp(need, h, 240)
				box.TextYAlignment = (nh > h) and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
				if f.Size.Y.Offset ~= nh then f.Size = UDim2.new(1, 0, 0, nh) end
			end
			box:GetPropertyChangedSignal("Text"):Connect(fit)
			box:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
			task.defer(fit)
		end
