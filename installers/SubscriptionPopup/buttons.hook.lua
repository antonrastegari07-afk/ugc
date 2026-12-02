-- 🔘 Boutons « Subsciption » du shop de points (x5 / x10)
-- Ils ont été copiés d'un bouton d'achat : leurs scripts copiés (achat du pass PERMANENT,
-- réduction Premium qui réécrit le prix…) sont DÉSACTIVÉS (pas supprimés) et le prix affiché
-- devient celui de l'abonnement. Le reste du bouton (taille, couleurs, contour…) n'est pas touché.
-- Tout est noté dans des attributs → la désinstallation remet exactement l'état d'avant.
local StarterGui = game:GetService("StarterGui")
local ROBUX = utf8.char(0xE002)
local PRICE = { [5] = 1599, [10] = 3199 }   -- prix par défaut (le vrai prix Roblox est relu en jeu)
local NAMES = { subsciption = true, subscription = true, subscribtion = true, subcription = true, subsription = true }
-- un script copié est désactivé s'il achète, offre ou réécrit un texte
local RISKY = { "Prompt", "Purchase", "Gift", "GAMEPASS", "GamePass", "ProductId", "%.Text%s*=", "gsub", "MarketplaceService" }

local isSubButtonRef
local function isSubButton(o)
	if not o:IsA("GuiButton") then return false end
	local n = string.lower((string.gsub(o.Name, "%s", "")))
	return NAMES[n] == true
end
local PASS_ID = { ["1893682680"] = 5, ["1891475116"] = 10 }   -- gamepass permanents x5 / x10
local function underSub(o)
	local a = o.Parent
	while a do
		if isSubButtonRef(a) then return true end
		a = a.Parent
	end
	return false
end
-- x5 ou x10 ? (dans l'ordre) 1) attribut SubscriptionMult déjà mis à la main, 2) le script d'achat du
-- cadre (son ID de gamepass), 3) le titre du cadre (« X10 Points BOOST »), 4) le nom du bouton d'achat voisin.
-- Les scripts COPIÉS dans les boutons Subsciption sont ignorés (ils peuvent contenir l'ID d'un autre pass).
local function multOf(btn)
	local forced = tonumber(btn:GetAttribute("SubscriptionMult"))
	if forced == 5 or forced == 10 then return forced, "attribut SubscriptionMult" end
	local f = btn.Parent
	for _ = 1, 4 do
		if not f or f:IsA("ScreenGui") then break end
		local found = {}
		for _, d in ipairs(f:GetDescendants()) do
			if (d:IsA("Script") or d:IsA("LocalScript")) and not underSub(d) then
				local ok, src = pcall(function() return d.Source end)
				if ok then
					for id, m in pairs(PASS_ID) do
						if string.find(src, id, 1, true) then found[m] = d end
					end
				end
			end
		end
		if found[5] and found[10] then break end
		if found[10] then return 10, "script d'achat du cadre : " .. found[10]:GetFullName() end
		if found[5] then return 5, "script d'achat du cadre : " .. found[5]:GetFullName() end
		f = f.Parent
	end
	f = btn.Parent
	for _ = 1, 4 do
		if not f or f:IsA("ScreenGui") then break end
		local t10, t5 = false, false
		for _, c in ipairs(f:GetChildren()) do
			if c:IsA("TextLabel") then
				local t = string.upper(c.Text)
				if string.find(t, "X10") then t10 = true end
				if string.find(t, "X5") then t5 = true end
			end
		end
		if t10 ~= t5 then return t10 and 10 or 5, "titre du cadre" end
		local b10, b5 = f:FindFirstChild("x10button") ~= nil, f:FindFirstChild("x5button") ~= nil
		if b10 ~= b5 then return b10 and 10 or 5, "bouton d'achat voisin" end
		f = f.Parent
	end
	return nil
end
isSubButtonRef = isSubButton
local function find()
	local shop = StarterGui:FindFirstChild("PointsShop")
	if not shop then return nil, "StarterGui ▸ PointsShop introuvable." end
	local out = {}
	for _, o in ipairs(shop:GetDescendants()) do
		if isSubButton(o) then table.insert(out, o) end
	end
	if #out == 0 then
		return nil, "aucun bouton « Subsciption » trouvé dans StarterGui ▸ PointsShop (il doit être dans le cadre du x5 ou du x10)."
	end
	return out
end
local function isScript(o) return o:IsA("Script") or o:IsA("LocalScript") end
local function enabled(o)
	local ok, v = pcall(function() return o.Enabled end)
	if ok then return v end
	return not o.Disabled
end
local function setEnabled(o, v)
	if not pcall(function() o.Enabled = v end) then o.Disabled = not v end
end
local function risky(o)
	local ok, src = pcall(function() return o.Source end)
	if not ok then return true end
	for _, pat in ipairs(RISKY) do
		if string.find(src, pat) then return true end
	end
	return false
end
local function priceLabel(btn)
	local best
	local cands = { btn }
	for _, d in ipairs(btn:GetDescendants()) do table.insert(cands, d) end
	for _, d in ipairs(cands) do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d:GetAttribute("SubUI_OrigText") ~= nil then return d end
	end
	for _, d in ipairs(cands) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local t = d.Text
			if string.find(t, ROBUX, 1, true) then return d end
			if not best and string.find(t, "%d%d%d") then best = d end
		end
	end
	return best
end
local function path(o) return (o:GetFullName():gsub("^StarterGui%.", "")) end

local H = {}
function H.prepare(reverse)
	local btns, err = find()
	if not btns then
		if reverse then return { installed = false, lines = {} } end
		return { err = err }
	end
	local lines, installed = {}, false
	-- deux boutons détectés au même niveau (ex. deux « x5 ») = détection impossible → on demande l'attribut
	local seen = {}
	for _, b in ipairs(reverse and {} or btns) do
		local m = multOf(b)
		if m and seen[m] and not (tonumber(b:GetAttribute("SubscriptionMult")) and tonumber(seen[m]:GetAttribute("SubscriptionMult"))) then
			return { err = string.format("deux boutons Subsciption sont reconnus comme x%d :\n      %s\n      %s\n"
				.. "   → sélectionne le bouton du x10 ▸ Attributs ▸ + ▸ Nombre « SubscriptionMult » = 10 "
				.. "(et 5 sur celui du x5), puis relance. Rien n'a été modifié.", m, path(seen[m]), path(b)) }
		end
		if m then seen[m] = b end
	end
	for _, b in ipairs(btns) do
		local m, why = multOf(b)
		if not m then return { err = path(b) .. " : impossible de savoir si c'est le x5 ou le x10. "
			.. "Sélectionne ce bouton ▸ Attributs ▸ + ▸ Nombre « SubscriptionMult » = 5 ou 10, puis relance." } end
		if b:GetAttribute("SubUI_Installed") then installed = true end
		table.insert(lines, string.format("🔘 bouton x%d : %s   (trouvé grâce au %s)", m, path(b), why))
		for _, d in ipairs(b:GetDescendants()) do
			if isScript(d) then
				local act = (enabled(d) and risky(d)) and "sera DÉSACTIVÉ (copie d'un script d'achat/prix)"
					or (enabled(d) and "gardé (ne touche ni achat ni prix)" or "déjà désactivé")
				table.insert(lines, string.format("      📜 %s %s : %s", d.ClassName, d.Name, act))
			end
		end
		local pl = priceLabel(b)
		table.insert(lines, pl and string.format("      💲 prix : « %s » → « %s%d »", pl.Text, ROBUX, PRICE[m])
			or "      ⚠️ aucun texte de prix trouvé dans ce bouton (le prix ne sera pas affiché)")
	end
	return { installed = installed, lines = lines }
end
function H.apply()
	local btns = find() or {}
	local lines = {}
	for _, b in ipairs(btns) do
		local m = multOf(b)
		if m and not b:GetAttribute("SubUI_Installed") then
			local n = 0
			for _, d in ipairs(b:GetDescendants()) do
				if isScript(d) and enabled(d) and risky(d) then
					setEnabled(d, false)
					d:SetAttribute("SubUI_Disabled", true)
					n += 1
				end
			end
			local pl = priceLabel(b)
			if pl then
				pl:SetAttribute("SubUI_OrigText", pl.Text)
				pl.Text = ROBUX .. tostring(PRICE[m])
			end
			-- le jeu lit cet attribut pour ouvrir la bonne fenêtre (x5 / x10)
			if b:GetAttribute("SubscriptionMult") == nil then
				b:SetAttribute("SubscriptionMult", m)
				b:SetAttribute("SubUI_SetMult", true)
			end
			b:SetAttribute("SubUI_Installed", true)
			table.insert(lines, string.format("🔘 x%d : %d script(s) copié(s) désactivé(s), prix → %s%d   (%s)", m, n, ROBUX, PRICE[m], path(b)))
		end
	end
	return lines
end
function H.revert()
	local btns = find() or {}
	local lines = {}
	for _, b in ipairs(btns) do
		if b:GetAttribute("SubUI_Installed") then
			for _, d in ipairs(b:GetDescendants()) do
				if isScript(d) and d:GetAttribute("SubUI_Disabled") then
					setEnabled(d, true)
					d:SetAttribute("SubUI_Disabled", nil)
				end
				if d:GetAttribute("SubUI_OrigText") ~= nil then
					d.Text = d:GetAttribute("SubUI_OrigText")
					d:SetAttribute("SubUI_OrigText", nil)
				end
			end
			if b:GetAttribute("SubUI_OrigText") ~= nil then
				b.Text = b:GetAttribute("SubUI_OrigText")
				b:SetAttribute("SubUI_OrigText", nil)
			end
			if b:GetAttribute("SubUI_SetMult") then
				b:SetAttribute("SubscriptionMult", nil)
				b:SetAttribute("SubUI_SetMult", nil)
			end
			b:SetAttribute("SubUI_Installed", nil)
			table.insert(lines, "↩️ bouton remis comme avant : " .. path(b))
		end
	end
	return lines
end
return H
