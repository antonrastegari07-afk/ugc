--[[
	SettingsExtras  (ModuleScript)   [SettingsPlus v1]
	Emplacement : ReplicatedStorage > SettingsExtras

	🌌 CIEL & ATMOSPHÈRE choisis dans Settings > Display
	  • 100 % LOCAL : seul le joueur voit son ciel, rien n'est envoyé aux autres.
	  • Ciels proposés (lus automatiquement, rien à configurer) :
	      - « day » et « night » posés directement dans Lighting (défaut = day + son atmosphère)
	      - chaque DOSSIER de Lighting (ex. « halloween », « christmas ») → ses Sky
	      - ReplicatedStorage > AdminAbuse_Skies → ses Sky
	    Ajoute un Sky dans un de ces dossiers : il apparaît tout seul dans la liste.
	  • Un ciel n'est JAMAIS déplacé ni détruit : on recopie ses images sur le ciel
	    « day » (ou « night ») déjà en place, et on remet l'original quand on revient.
	    Les scripts cachés dans un modèle de ciel ne sont donc jamais copiés.
]]

local Lighting          = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local X = {}
X.SKY_FOLDER = "AdminAbuse_Skies"

local SKY_PROPS = {
	"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp",
	"SunTextureId", "MoonTextureId", "SunAngularSize", "MoonAngularSize",
	"StarCount", "CelestialBodiesShown", "SkyboxOrientation",
}
local FOLDER_ICON = { halloween = "🎃", christmas = "🎄", noel = "🎄", ["noël"] = "🎄", winter = "❄️" }

local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
local function nice(s)
	s = trim(s)
	return s:sub(1, 1):upper() .. s:sub(2)
end
local function byName(a, b) return a.Name:lower() < b.Name:lower() end
local function kids(folder, class)
	local out = {}
	for _, c in ipairs(folder:GetChildren()) do
		if c:IsA(class) then table.insert(out, c) end
	end
	table.sort(out, byName)
	return out
end
-- Dossiers de Lighting qui contiennent au moins un objet de cette classe
local function lightingFolders(class)
	local out = {}
	for _, f in ipairs(Lighting:GetChildren()) do
		if f:IsA("Folder") and f.Name:sub(1, 1) ~= "_" and #kids(f, class) > 0 then
			table.insert(out, f)
		end
	end
	table.sort(out, byName)
	return out
end

---------------------------------------------------------------------
-- 📋 LISTES (lues à chaque ouverture : toujours à jour)
---------------------------------------------------------------------
function X.skyOptions()
	local out = {
		{ header = "Classic" },
		{ value = "day",   name = "Day",   icon = "☀️" },
		{ value = "night", name = "Night", icon = "🌙" },
	}
	for _, f in ipairs(lightingFolders("Sky")) do
		table.insert(out, { header = nice(f.Name) })
		local ic = FOLDER_ICON[trim(f.Name):lower()] or "🌌"
		for _, s in ipairs(kids(f, "Sky")) do
			table.insert(out, { value = "L:" .. f.Name .. "/" .. s.Name, name = s.Name, icon = ic })
		end
	end
	local aa = ReplicatedStorage:FindFirstChild(X.SKY_FOLDER)
	if aa then
		local list = kids(aa, "Sky")
		if #list > 0 then
			table.insert(out, { header = "Special" })
			for _, s in ipairs(list) do
				table.insert(out, { value = "A:" .. s.Name, name = s.Name, icon = "✨" })
			end
		end
	end
	return out
end

function X.atmoOptions()
	local out = {
		{ value = "auto",  name = "Auto (matches the sky)", icon = "✨" },
		{ value = "day",   name = "Day",   icon = "☀️" },
		{ value = "night", name = "Night", icon = "🌙" },
	}
	for _, f in ipairs(lightingFolders("Atmosphere")) do
		table.insert(out, { header = nice(f.Name) })
		for _, a in ipairs(kids(f, "Atmosphere")) do
			table.insert(out, { value = "L:" .. f.Name .. "/" .. a.Name, name = a.Name, icon = "🌫️" })
		end
	end
	table.insert(out, { value = "none", name = "None (clear air)", icon = "🚫" })
	return out
end

---------------------------------------------------------------------
-- 🔎 RETROUVER UN OBJET À PARTIR DE SA CLÉ
---------------------------------------------------------------------
local function find(key, class)
	if type(key) ~= "string" then return nil end
	local kind, rest = key:sub(1, 2), key:sub(3)
	local folder, obj
	if kind == "L:" then
		local fname, oname = rest:match("^(.-)/(.+)$")
		folder = fname and Lighting:FindFirstChild(fname)
		obj = folder and folder:FindFirstChild(oname)
	elseif kind == "A:" then
		folder = ReplicatedStorage:FindFirstChild(X.SKY_FOLDER)
		obj = folder and folder:FindFirstChild(rest)
	end
	if obj and obj:IsA(class) then return obj, folder end
	return nil
end

---------------------------------------------------------------------
-- 🎨 APPLIQUER
---------------------------------------------------------------------
local S = { base = nil, storage = nil, skyOrig = nil, skyOn = nil, atmoClone = nil }

-- Objets « day » / « night » posés dans Lighting (lus UNE fois, au tout début)
local function base()
	if S.base then return S.base end
	local b = { day = { others = {} }, night = { others = {} } }
	for _, o in ipairs(Lighting:GetChildren()) do
		local n = o.Name:lower()
		if n == "day" or n == "night" then
			if o:IsA("Sky") then b[n].sky = b[n].sky or o
			elseif o:IsA("Atmosphere") then b[n].atmo = b[n].atmo or o
			else table.insert(b[n].others, o) end
		end
	end
	S.base = b
	return b
end

-- Dossier local où on range ce qui n'est pas affiché (jamais détruit)
function X.init(storage)
	S.storage = storage
	base()
end

local function park(o, show)
	if not o then return end
	local want = show and Lighting or S.storage
	if want and o.Parent ~= want then pcall(function() o.Parent = want end) end
end

function X.apply(skyKey, atmoKey)
	local b = base()
	if type(skyKey) ~= "string" or skyKey == "" then skyKey = "day" end
	if type(atmoKey) ~= "string" or atmoKey == "" then atmoKey = "auto" end

	local custom, srcFolder = find(skyKey, "Sky")
	local mode = (skyKey == "night") and "night" or "day"   -- un ciel perso s'affiche sur le ciel « day »
	local carrier = b[mode].sky

	-- 1) Remettre le ciel d'origine si on l'avait habillé
	if S.skyOrig and S.skyOn then
		local on, orig = S.skyOn, S.skyOrig
		S.skyOrig, S.skyOn = nil, nil
		for p, v in pairs(orig) do pcall(function() on[p] = v end) end
	end
	-- 2) Habiller le ciel avec celui choisi (copie des images, rien n'est déplacé)
	if custom and carrier then
		local orig = {}
		for _, p in ipairs(SKY_PROPS) do
			local ok, v = pcall(function() return carrier[p] end)
			if ok then orig[p] = v end
		end
		S.skyOrig, S.skyOn = orig, carrier
		for p in pairs(orig) do
			pcall(function() carrier[p] = custom[p] end)
		end
	end
	park(b.day.sky, mode == "day")
	park(b.night.sky, mode == "night")
	for _, m in ipairs({ "day", "night" }) do
		for _, o in ipairs(b[m].others) do pcall(function() o.Enabled = (m == mode) end) end
	end

	-- 3) Atmosphère
	local atmoMode, folderAtmo = nil, nil
	if atmoKey == "none" then
		atmoMode = "none"
	elseif atmoKey == "day" or atmoKey == "night" then
		atmoMode = atmoKey
	elseif atmoKey ~= "auto" then
		folderAtmo = find(atmoKey, "Atmosphere")
		atmoMode = folderAtmo and "folder" or mode
	else
		-- Auto : l'atmosphère rangée avec le ciel choisi (même nom, ou la seule du dossier), sinon celle du mode
		if custom and srcFolder then
			folderAtmo = srcFolder:FindFirstChild(custom.Name .. " Atmosphere")
			if not (folderAtmo and folderAtmo:IsA("Atmosphere")) then
				local list = kids(srcFolder, "Atmosphere")
				folderAtmo = (#list == 1) and list[1] or nil
			end
		end
		atmoMode = folderAtmo and "folder" or mode
	end
	if S.atmoClone and (atmoMode ~= "folder" or S.atmoClone:GetAttribute("From") ~= folderAtmo:GetFullName()) then
		S.atmoClone:Destroy()
		S.atmoClone = nil
	end
	if atmoMode == "folder" and not S.atmoClone then
		local c = folderAtmo:Clone()
		c:ClearAllChildren()
		c.Name = "_SettingsAtmosphere"
		c:SetAttribute("From", folderAtmo:GetFullName())
		c.Parent = Lighting
		S.atmoClone = c
	end
	park(b.day.atmo, atmoMode == "day")
	park(b.night.atmo, atmoMode == "night")
end

return X
