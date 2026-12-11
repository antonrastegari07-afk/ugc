
--════════════════════════════════════════════════════════════════════════════
-- ☑️ BLOC VERIFIED — joueurs VÉRIFIÉS (badge Roblox) qui ont rejoint le jeu   [VerifiedJoins168]
--   Liste commune à tous les serveurs (200 derniers), du plus récent au plus ancien.
--   🟢 = sur TON serveur maintenant · 👤 Profil = sa fiche admin complète (comme 👤 PROFILE).
--   Prérequis serveur : le bloc [VerifiedJoins168] de Admin server (même installeur).
--════════════════════════════════════════════════════════════════════════════
;(function()
	local BLUE = Color3.fromRGB(29, 155, 240)
	local S = { data = nil, loading = false, err = nil, shown = 30 }
	local screen
	local function ago(t)
		local a = os.time() - (tonumber(t) or 0)
		if a < 60 then return "à l'instant" end
		if a < 3600 then return "il y a " .. math.floor(a / 60) .. " min" end
		if a < 86400 then return "il y a " .. math.floor(a / 3600) .. " h" end
		return "il y a " .. math.floor(a / 86400) .. " j"
	end
	local function load()
		if S.loading then return end
		S.loading = true
		task.spawn(function()
			local f = ReplicatedStorage:FindFirstChild("AdminGetVerifiedJoins")
			local res
			if f then
				local ok, r = pcall(function() return f:InvokeServer() end)
				res = ok and r or nil
			end
			S.loading = false
			if type(res) == "table" and res.ok then
				S.data, S.err = res, nil
			else
				S.err = (type(res) == "table" and res.msg) or (f and "réponse invalide" or "Admin server pas à jour (installe VerifiedJoins168)")
			end
			if currentScreen == "verifiedjoins" and window.Visible then screen(false) end
		end)
	end
	local function note(parent, order, text, col)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, IS_MOBILE and 46 or 54)
		f.BackgroundColor3 = C.BG_DARK
		f.BorderSizePixel = 0
		f.LayoutOrder = order
		f.ZIndex = 11
		f.Parent = parent
		corner(f, 9)
		label(f, { text = text, size = UDim2.new(1, -16, 1, 0), position = UDim2.new(0, 8, 0, 0), color = col or C.TEXT_GREY,
			textSize = IS_MOBILE and 11 or 13, wrapped = true, zIndex = 12 })
	end
	local function row(parent, order, e, here)
		local h = IS_MOBILE and 48 or 56
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, h)
		f.BackgroundColor3 = C.BG_DARK
		f.BorderSizePixel = 0
		f.LayoutOrder = order
		f.ZIndex = 11
		f.Parent = parent
		corner(f, 9) ; stroke(f, here and C.GREEN or C.BORDER_SUBTLE, 1)
		local a = h - 10
		local av = Instance.new("ImageLabel")
		av.Size = UDim2.new(0, a, 0, a)
		av.Position = UDim2.new(0, 5, 0.5, 0)
		av.AnchorPoint = Vector2.new(0, 0.5)
		av.BackgroundColor3 = C.BG_ITEM
		av.BorderSizePixel = 0
		av.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(tonumber(e.u) or 1) .. "&w=60&h=60"
		av.ZIndex = 12
		av.Parent = f
		corner(av, a)
		local x = a + 14
		local bw = IS_MOBILE and 78 or 104
		local title = utf8.char(0xE000) .. " " .. tostring(e.d or e.n or e.u)
		if tonumber(e.p) == 1 then title = title .. "  " .. utf8.char(0xE001) end
		label(f, { text = title, size = UDim2.new(1, -x - bw - 12, 0, IS_MOBILE and 18 or 22), position = UDim2.new(0, x, 0, 4),
			xAlign = Enum.TextXAlignment.Left, color = C.TEXT_WHITE, textSize = IS_MOBILE and 13 or 16, truncate = true, zIndex = 12 })
		local visits = (tonumber(e.c) or 1) > 1 and ("  ·  " .. tostring(e.c) .. " visites") or ""
		local sub = "@" .. tostring(e.n or "?") .. "  ·  " .. (here and "🟢 sur ton serveur" or ago(e.t)) .. visits
		label(f, { text = sub, size = UDim2.new(1, -x - bw - 12, 0, 14), position = UDim2.new(0, x, 0, IS_MOBILE and 26 or 31),
			xAlign = Enum.TextXAlignment.Left, color = here and C.GREEN or C.TEXT_GREY, textSize = IS_MOBILE and 9 or 11, truncate = true, zIndex = 12 })
		local bc = Instance.new("Frame")
		bc.AnchorPoint = Vector2.new(1, 0.5)
		bc.Position = UDim2.new(1, -6, 0.5, 0)
		bc.Size = UDim2.new(0, bw, 0, h - 14)
		bc.BackgroundTransparency = 1
		bc.ZIndex = 12
		bc.Parent = f
		local b = actionButton(bc, { color = BLUE, strokeColor = C.BORDER_BRIGHT, text = "👤 Profil",
			textSize = IS_MOBILE and 11 or 13, radius = 8, zIndex = 13 })
		b.MouseButton1Click:Connect(function()
			openProfileDetail(tostring(e.n or e.u), function() screen(false) end)
		end)
	end
	screen = function(fresh)
		currentScreen = "verifiedjoins"
		if fresh then S.data, S.shown = nil, 30 end
		local body = buildScreen("☑️ VERIFIED — QUI A REJOINT", true, BLUE, nil, function()
			S.data = nil ; load() ; screen(false)
		end)
		if not S.data then
			if S.err then note(body, 1, "⚠️ " .. tostring(S.err), C.ORANGE) ; S.err = nil return end
			load()
			note(body, 1, "Chargement…")
			return
		end
		local list = S.data.list or {}
		local hereSet = {}
		for _, u in ipairs(S.data.here or {}) do hereSet[u] = true end
		local nHere = 0
		for _, e in ipairs(list) do if hereSet[e.u] then nHere += 1 end end
		note(body, 1, string.format("☑️ %d joueur(s) vérifié(s) ont rejoint ton jeu (les %d derniers, tous serveurs) · 🟢 %d sur ton serveur maintenant.",
			#list, S.data.max or 200, nHere), C.TEXT_WHITE)
		if #list == 0 then
			note(body, 2, "Personne pour l'instant. Dès qu'un joueur avec le badge vérifié Roblox rejoint, il apparaît ici.")
			return
		end
		for i, e in ipairs(list) do
			if i > S.shown then break end
			if type(e) == "table" and e.u then row(body, 10 + i, e, hereSet[e.u] == true) end
		end
		if #list > S.shown then
			local holder = Instance.new("Frame")
			holder.Size = UDim2.new(1, 0, 0, IS_MOBILE and 34 or 40)
			holder.BackgroundTransparency = 1
			holder.LayoutOrder = 10000
			holder.ZIndex = 11
			holder.Parent = body
			local more = actionButton(holder, { color = C.BG_LIGHT, strokeColor = C.BORDER_BRIGHT,
				text = "⬇️ Voir plus (" .. (#list - S.shown) .. ")", textSize = IS_MOBILE and 12 or 14, radius = 9, zIndex = 12 })
			more.MouseButton1Click:Connect(function() S.shown += 30 ; screen(false) end)
		end
	end

	table.insert(ACTIONS, { id = "verifiedjoins", name = "☑️ VERIFIED", color = BLUE })
	if economy.HOME_TABS and economy.HOME_TABS[1] and type(economy.HOME_TABS[1].ids) == "table" then
		table.insert(economy.HOME_TABS[1].ids, "verifiedjoins")   -- onglet 👥 Joueurs
	end
	local previousOpenAction = openAction
	openAction = function(a)
		if a and a.id == "verifiedjoins" then screen(true) return end
		return previousOpenAction(a)
	end
end)()

print("✅ ADMIN PANEL CLIENT chargé (Mobile: " .. tostring(IS_MOBILE) .. ")")