-- 🎁 ABONNEMENT OFFERT  [GiftSub v1]
--   Appelé par « GIFT system » quand il LIVRE un cadeau « subscription » (receveur en jeu,
--   données chargées). Même écriture atomique que l'achat : l'identifiant d'achat du cadeau
--   est mémorisé → un cadeau ne donne JAMAIS deux fois ses jours.
--   Retour : true · false, "already" (pass permanent du même niveau → compensé par le
--   système de cadeaux) · false, "<raison>" (pas prêt : le cadeau reste en file, rien n'est perdu).
--════════════════════════════════════════════════════════════
_G.TimedPassGift = function(player, mult, giftPid)
	mult = tonumber(mult)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or not player.Parent then return false, "absent" end
	if not mult or not CONFIG.PRODUCTS[mult] then return false, "bad_mult" end
	local uid = player.UserId
	local function ready()
		if not loaded[uid] then return false end                      -- abonnement pas encore lu
		local c = permOwned[uid]
		if not c or c[mult] == nil then return false end              -- gamepass pas encore vérifié
		if _G.PermBoosts and _G.PermBoosts.isLoaded then
			local okL, l = pcall(_G.PermBoosts.isLoaded, uid)
			if not (okL and l == true) then return false end          -- x5/x10 offerts pas encore lus
		end
		return true
	end
	-- à la connexion, les cadeaux sont livrés après 5 s : on attend (2 min max) que tout soit lu
	local t0 = os.clock()
	while not ready() and player.Parent and os.clock() - t0 < 120 do task.wait(1) end
	if not ready() or not player.Parent then return false, "loading" end
	if ownsPerm(uid, mult) then return false, "already" end
	local pid = "gift_" .. (giftPid ~= nil and tostring(giftPid) or game:GetService("HttpService"):GenerateGUID(false))
	local days = tonumber(CONFIG.PRODUCTS[mult].days) or 30
	local duplicate, newExp, snapshot = false, nil, nil
	local ok = pcall(function()
		STORE:UpdateAsync("tp_" .. uid, function(old)
			old = type(old) == "table" and old or {}
			old.e = type(old.e) == "table" and old.e or {}
			old.tx = type(old.tx) == "table" and old.tx or {}
			if old.tx[pid] then duplicate = true ; snapshot = old ; return nil end
			local now = os.time()
			local key = tostring(mult)
			local base = math.max(now, tonumber(old.e[key]) or 0)
			newExp = math.min(base + days * DAY, now + CONFIG.MAX_AHEAD)
			old.e[key] = newExp
			old.tx[pid] = now
			old.cb = (tonumber(old.cb) or 0) + math.floor(mult * days * DAY * CONFIG.CAP_MARGIN)
			local n, oldest, oldestK = 0, math.huge, nil
			for k, t in pairs(old.tx) do
				n += 1
				if t < oldest then oldest, oldestK = t, k end
			end
			if n > 60 and oldestK then old.tx[oldestK] = nil end
			duplicate = false
			snapshot = old
			return old
		end)
	end)
	if not ok then return false, "save_failed" end
	if snapshot then data[uid] = { e = snapshot.e, cb = tonumber(snapshot.cb) or 0 } end
	announce(uid, true)
	if not duplicate then
		print(string.format("🎁 [TimedPass] abonnement OFFERT à %s : x%d jusqu'au %s (cadeau %s)", player.Name, mult,
			os.date("!%Y-%m-%d %H:%M UTC", newExp or 0), pid))
	end
	return true
end

--════════════════════════════════════════════════════════════
-- 📱 INFOS POUR LE CLIENT (fenêtre de choix du shop)
