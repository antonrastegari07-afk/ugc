--════════════════════════════════════════════════════════════════════════════
-- ⭐ ADMIN FAVORIS — les joueurs que chaque admin a mis en favori   [MultiReg v3]
--    📍 Script (serveur) dans ServerScriptService. Créé par l'installeur Multiplicateurs_MAJ3.
--    Une fiche par admin (DataStore « AdminFavorites_v1 »), 300 favoris max.
--    Admins uniquement ; 1 lecture à l'ouverture, 1 écriture par ajout / retrait.
--════════════════════════════════════════════════════════════════════════════
local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local DSS     = game:GetService("DataStoreService")

local ADMIN = {
	[3203521470] = true, [11017023724] = true, [8456613930] = true,
	[8142402169] = true, [10420404767] = true,
}
local STORE = DSS:GetDataStore("AdminFavorites_v1")
local MAX = 300

local fn = RS:FindFirstChild("AdminFavorites")
if not fn then
	fn = Instance.new("RemoteFunction")
	fn.Name = "AdminFavorites"
	fn.Parent = RS
end

local last = {}
local function clean(s, n)
	if type(s) ~= "string" then return nil end
	s = s:gsub("[%c]", ""):sub(1, n or 40)
	return s ~= "" and s or nil
end

fn.OnServerInvoke = function(player, action, a)
	if not player or not ADMIN[player.UserId] then return { ok = false, msg = "non admin" } end
	local t = os.clock()
	if last[player] and t - last[player] < 0.4 then return { ok = false, msg = "trop rapide" } end
	last[player] = t
	local key = "f_" .. player.UserId
	if action == "list" then
		local ok, v = pcall(function() return STORE:GetAsync(key) end)
		if not ok then return { ok = false, msg = "lecture impossible, réessaie" } end
		return { ok = true, list = type(v) == "table" and type(v.l) == "table" and v.l or {} }
	elseif action == "add" or action == "remove" then
		a = type(a) == "table" and a or {}
		local uid = tonumber(a.u)
		if not uid or uid <= 0 or uid ~= math.floor(uid) then return { ok = false, msg = "ID invalide" } end
		local out
		local ok = pcall(function()
			STORE:UpdateAsync(key, function(old)
				old = type(old) == "table" and old or {}
				local l = type(old.l) == "table" and old.l or {}
				for i = #l, 1, -1 do
					if tonumber(type(l[i]) == "table" and l[i].u) == uid then table.remove(l, i) end
				end
				if action == "add" then
					table.insert(l, 1, { u = uid, n = clean(a.n, 30), d = clean(a.d, 40), at = os.time() })
					while #l > MAX do table.remove(l) end
				end
				old.l = l
				out = l
				return old
			end)
		end)
		if not ok then return { ok = false, msg = "enregistrement impossible, réessaie" } end
		return { ok = true, list = out or {} }
	end
	return { ok = false, msg = "action inconnue" }
end
Players.PlayerRemoving:Connect(function(p) last[p] = nil end)
print("⭐ [AdminFavorites] prêt")
