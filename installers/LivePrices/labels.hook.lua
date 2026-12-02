-- 💎 Boutons d'achat qui ont un script « reduction 10% plus » / « reduc text »
-- Pour chacun : on trouve le TextLabel du prix et l'ID du pass / produit (dans le script
-- d'achat juste à côté), on les note en attributs sur le TextLabel, et le script qui
-- devinait -10 % est DÉSACTIVÉ (pas supprimé). Le LocalScript « LivePrices » affiche
-- ensuite le prix exact que Roblox fait payer au joueur.
-- Si l'ID n'est pas trouvé avec certitude → le bouton n'est PAS touché.
local StarterGui = game:GetService("StarterGui")

local function isDiscountScript(s)
	if not s:IsA("LocalScript") then return false end
	local ok, src = pcall(function() return s.Source end)
	if not ok then return false end
	return string.find(src, "MembershipType.Premium", 1, true) ~= nil
		and string.find(src, "0.9", 1, true) ~= nil
		and string.find(src, 'match("%d+")', 1, true) ~= nil
end
local function enabled(o)
	local ok, v = pcall(function() return o.Enabled end)
	if ok then return v end
	return not o.Disabled
end
local function setEnabled(o, v)
	if not pcall(function() o.Enabled = v end) then o.Disabled = not v end
end
local function codeOnly(src)
	local out = {}
	for line in string.gmatch(src .. "\n", "(.-)\n") do
		if not string.match(line, "^%s*%-%-") then table.insert(out, line) end
	end
	return table.concat(out, "\n")
end
-- ID du pass / produit dans les scripts à côté (un seul ID trouvé = certitude)
local function findId(scope, except)
	local found, n, seen = nil, 0, {}
	for _, c in ipairs(scope:GetChildren()) do
		if c ~= except and (c:IsA("LocalScript") or c:IsA("Script")) and not isDiscountScript(c) then
			local ok, src = pcall(function() return c.Source end)
			if ok then
				src = codeOnly(src)
				for kind, pat in pairs({ GamePass = "local%s+GAMEPASS_ID%s*=%s*(%d+)", Product = "local%s+PRODUCT_ID%s*=%s*(%d+)" }) do
					for id in string.gmatch(src, pat) do
						local key = kind .. id
						if not seen[key] then
							seen[key] = true
							n += 1
							found = { key = key, kind = kind, id = tonumber(id) }
						end
					end
				end
			end
		end
	end
	if n == 1 then return found end
	return nil, (n == 0 and "aucun ID de pass/produit trouvé à côté" or "plusieurs ID différents à côté")
end
local function analyse(s)
	local p = s.Parent
	local label, scope
	if p:IsA("TextLabel") then
		label, scope = p, p.Parent
	else
		label, scope = p:FindFirstChildWhichIsA("TextLabel"), p
	end
	if not label then return nil, "pas de TextLabel de prix" end
	if not string.find(label.Text, "%d") then return nil, "le texte « " .. label.Text .. " » n'a pas de prix" end
	local f, why = findId(scope, s)
	if not f then return nil, why end
	return { label = label, kind = f.kind, id = f.id }
end
local function all()
	local out = {}
	for _, d in ipairs(StarterGui:GetDescendants()) do
		if isDiscountScript(d) then table.insert(out, d) end
	end
	return out
end
local function path(o) return (o:GetFullName():gsub("^StarterGui%.", "")) end

local H = {}
function H.prepare(reverse)
	local lines, installed = {}, false
	for _, s in ipairs(all()) do
		if s:GetAttribute("LivePrice_Disabled") then
			installed = true
		elseif not reverse then
			if not enabled(s) then
				table.insert(lines, "⏭️ déjà désactivé, pas touché : " .. path(s))
			else
				local a, why = analyse(s)
				if a then
					table.insert(lines, string.format("💎 %s  →  %s %d (prix exact du joueur)", path(a.label), a.kind, a.id))
				else
					table.insert(lines, "⏭️ pas touché (" .. why .. ") : " .. path(s))
				end
			end
		end
	end
	return { installed = installed, lines = lines }
end
function H.apply()
	local lines, n = {}, 0
	for _, s in ipairs(all()) do
		if enabled(s) and not s:GetAttribute("LivePrice_Disabled") then
			local a = analyse(s)
			if a then
				a.label:SetAttribute("LivePriceId", a.id)
				a.label:SetAttribute("LivePriceType", a.kind)
				setEnabled(s, false)
				s:SetAttribute("LivePrice_Disabled", true)
				n += 1
			end
		end
	end
	table.insert(lines, "💎 " .. n .. " bouton(s) affichent maintenant le prix exact du joueur")
	return lines
end
function H.revert()
	local lines, n = {}, 0
	for _, s in ipairs(all()) do
		if s:GetAttribute("LivePrice_Disabled") then
			setEnabled(s, true)
			s:SetAttribute("LivePrice_Disabled", nil)
			n += 1
		end
	end
	for _, d in ipairs(StarterGui:GetDescendants()) do
		if d:GetAttribute("LivePriceId") ~= nil then
			d:SetAttribute("LivePriceId", nil)
			d:SetAttribute("LivePriceType", nil)
		end
	end
	table.insert(lines, "↩️ " .. n .. " script(s) de réduction remis comme avant")
	return lines
end
return H
