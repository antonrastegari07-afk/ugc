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

local function isSubButton(o)
	if not o:IsA("GuiButton") then return false end
	local n = string.lower((string.gsub(o.Name, "%s", "")))
	return NAMES[n] == true
end
local function multOf(btn)
	local f = btn.Parent
	for _ = 1, 3 do
		if not f then break end
		if f:FindFirstChild("x10button") then return 10 end
		if f:FindFirstChild("x5button") then return 5 end
		f = f.Parent
	end
	return nil
end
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
	for _, b in ipairs(btns) do
		local m = multOf(b)
		if not m then return { err = path(b) .. " : impossible de savoir si c'est le x5 ou le x10 (pas de x5button / x10button à côté)." } end
		if b:GetAttribute("SubUI_Installed") then installed = true end
		table.insert(lines, string.format("🔘 bouton x%d : %s", m, path(b)))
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
			b:SetAttribute("SubUI_Installed", nil)
			table.insert(lines, "↩️ bouton remis comme avant : " .. path(b))
		end
	end
	return lines
end
return H
