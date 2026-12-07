	local screen   -- forward decl

	-- [Fixes128] 🧱 BLOCS DE TEXTE DU WHAT'S NEW
	--  Un texte qui commence par « @@ » est une suite de blocs. Chaque bloc :
	--     @@type|couleur|taille     ← ligne d'en-tête
	--     le texte du bloc          ← une ou plusieurs lignes
	--  type    : title, subtitle, text, important, list, small, divider
	--  couleur : RRGGBB, ou vide = la couleur normale du type
	--  taille  : 1 à 5 (XS, S, M, L, XL), ou 0 = taille normale
	--  Un ancien texte (sans « @@ ») s'affiche exactement comme avant.
	local WNB = {}
	do
		local FAM = "rbxasset://fonts/families/BuilderSans.json"
		WNB.FACES = {
			fredoka = Font.fromEnum(Enum.Font.FredokaOne),
			bold    = Font.new(FAM, Enum.FontWeight.Bold),
			medium  = Font.new(FAM, Enum.FontWeight.Medium),
			regular = Font.new(FAM, Enum.FontWeight.Regular),
		}
		-- m = taille sur mobile, d = taille sur PC (en jeu, taille « M »)
		WNB.TYPES = {
			title     = { name = "Titre",      face = "fredoka", m = 24, d = 30, col = "FFFFFF" },
			subtitle  = { name = "Sous-titre", face = "bold",    m = 20, d = 24, col = "FFD24A" },
			text      = { name = "Texte",      face = "medium",  m = 17, d = 20, col = "E8EAF0" },
			important = { name = "Important",  face = "bold",    m = 17, d = 20, col = "FFD24A", box = true },
			list      = { name = "Liste",      face = "medium",  m = 17, d = 20, col = "E8EAF0", bullet = true },
			small     = { name = "Petit",      face = "regular", m = 14, d = 16, col = "969CAA" },
			divider   = { name = "Ligne",      line = true, col = "3A3E4C" },
		}
		WNB.ORDER  = { "title", "subtitle", "text", "important", "list", "small", "divider" }
		WNB.MULT   = { 0.8, 0.9, 1, 1.2, 1.45 }
		WNB.SIZES  = { "XS", "S", "M", "L", "XL" }
		WNB.COLORS = { "FFFFFF", "FFD24A", "FF9A3C", "FF5A5A", "5AD27A", "5AB4FF", "B48CFF", "FF7EC8", "969CAA" }

		function WNB.parse(body)
			if type(body) ~= "string" or body:sub(1, 2) ~= "@@" then return nil end
			local out, cur = {}, nil
			for line in (body .. "\n"):gmatch("([^\n]*)\n") do
				local ty, hex, sz = line:match("^@@(%a+)|(%x*)|(%d*)%s*$")
				if ty then
					ty = ty:lower()
					cur = { type = WNB.TYPES[ty] and ty or "text", color = hex,
						size = math.clamp(tonumber(sz) or 0, 0, 5), lines = {} }
					out[#out + 1] = cur
				elseif cur then
					cur.lines[#cur.lines + 1] = line
				end
			end
			for _, b in ipairs(out) do
				b.text = table.concat(b.lines, "\n")
				b.lines = nil
			end
			return out
		end

		function WNB.encode(blocks)
			local parts = {}
			for _, b in ipairs(blocks) do
				local t = (tostring(b.text or ""):gsub("\r", ""))
				t = (t:gsub("\n@@", "\n @@"))
				if t:sub(1, 2) == "@@" then t = " " .. t end
				parts[#parts + 1] = "@@" .. b.type .. "|" .. (b.color or "") .. "|"
					.. tostring(b.size or 0) .. "\n" .. t
			end
			return table.concat(parts, "\n")
		end

		-- Texte brut (pour les aperçus d'une ligne)
		function WNB.plain(body)
			local bl = WNB.parse(body)
			if not bl then return tostring(body or "") end
			local t = {}
			for _, b in ipairs(bl) do
				if b.text and b.text:match("%S") then t[#t + 1] = b.text end
			end
			return table.concat(t, " · ")
		end

		function WNB.color(h, fallback)
			if type(h) == "string" and #h == 6 and h:match("^%x+$") then
				local ok, c = pcall(Color3.fromHex, h)
				if ok and c then return c end
			end
			return Color3.fromHex(fallback or "FFFFFF")
		end

		-- Dessine les blocs dans parent (qui a un UIListLayout).
		-- k = échelle (1 en jeu, plus petit dans l'aperçu admin), z = ZIndex.
		-- Renvoie le dernier LayoutOrder utilisé.
		function WNB.render(parent, blocks, order, k, z)
			for _, b in ipairs(blocks) do
				local T = WNB.TYPES[b.type] or WNB.TYPES.text
				order += 1
				if T.line then
					local hold = Instance.new("Frame")
					hold.Size = UDim2.new(1, 0, 0, math.floor(14 * k + 0.5))
					hold.BackgroundTransparency = 1
					hold.LayoutOrder = order
					hold.ZIndex = z
					hold.Parent = parent
					local ln = Instance.new("Frame")
					ln.AnchorPoint = Vector2.new(0, 0.5)
					ln.Position = UDim2.fromScale(0, 0.5)
					ln.Size = UDim2.new(1, 0, 0, 2)
					ln.BackgroundColor3 = WNB.color(b.color, T.col)
					ln.BorderSizePixel = 0
					ln.ZIndex = z
					ln.Parent = hold
				else
					local text = (tostring(b.text or ""):gsub("%s+$", ""))
					if T.bullet then
						local lines = {}
						for line in (text .. "\n"):gmatch("([^\n]*)\n") do
							if line:match("%S") then
								lines[#lines + 1] = "•  " .. (line:gsub("^%s+", ""))
							end
						end
						text = table.concat(lines, "\n")
					end
					if text ~= "" then
						local mult = WNB.MULT[b.size] or 1
						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.new(1, 0, 0, 0)
						lbl.AutomaticSize = Enum.AutomaticSize.Y
						lbl.BackgroundTransparency = 1
						lbl.FontFace = WNB.FACES[T.face]
						lbl.Text = text
						lbl.RichText = false
						lbl.TextSize = math.max(8, math.floor((IS_MOBILE and T.m or T.d) * mult * k + 0.5))
						lbl.TextWrapped = true
						lbl.TextXAlignment = Enum.TextXAlignment.Left
						lbl.TextYAlignment = Enum.TextYAlignment.Top
						if T.box then
							-- Encadré : fond teinté + contour de la couleur choisie, texte blanc
							local acc = WNB.color(b.color, T.col)
							local box = Instance.new("Frame")
							box.Size = UDim2.new(1, 0, 0, 0)
							box.AutomaticSize = Enum.AutomaticSize.Y
							box.BackgroundColor3 = acc:Lerp(Color3.fromRGB(14, 16, 22), 0.82)
							box.BorderSizePixel = 0
							box.LayoutOrder = order
							box.ZIndex = z
							box.Parent = parent
							corner(box, math.floor(8 * k + 0.5))
							local st = Instance.new("UIStroke")
							st.Color = acc
							st.Thickness = 1.5
							st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							st.Parent = box
							local p = Instance.new("UIPadding")
							p.PaddingTop = UDim.new(0, math.floor(8 * k + 0.5))
							p.PaddingBottom = UDim.new(0, math.floor(8 * k + 0.5))
							p.PaddingLeft = UDim.new(0, math.floor(11 * k + 0.5))
							p.PaddingRight = UDim.new(0, math.floor(11 * k + 0.5))
							p.Parent = box
							lbl.TextColor3 = Color3.new(1, 1, 1)
							lbl.ZIndex = z + 1
							lbl.Parent = box
						else
							lbl.TextColor3 = WNB.color(b.color, T.col)
							lbl.LayoutOrder = order
							lbl.ZIndex = z
							lbl.Parent = parent
						end
					end
				end
			end
			return order
		end
	end

	WNB.MAX = 3000  -- [Fixes128] doit rester ≤ LIMITS.body du serveur EVENT INFO
