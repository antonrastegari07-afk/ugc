-- [Noel180] 📦 stock : nombre de numéros déjà sortis (lu au plus toutes les maxAge secondes) et restants
function S.Stock() return STOCK end
function S.Issued(maxAge)
	if issuedCache ~= nil and os.clock() - issuedAt < (maxAge or 30) then return issuedCache end
	local ok, v = get("counter")
	if ok then issuedCache, issuedAt = tonumber(v) or 0, os.clock() end
	return issuedCache
end
function S.Remaining(maxAge)
	if STOCK <= 0 then return nil end
	local n = S.Issued(maxAge)
	if n == nil then return nil end
	return math.max(0, STOCK - n)
end

-- écrit le numéro du joueur sous « owner_ » (son marteau) ou « hold_ » (simple réservation, hold = true).
--  Un numéro déjà écrit sous cette clé (autre serveur) est toujours gardé.
local function writeRec(uid, serial, hold)
	local final
	local okO, errO = update((hold and "hold_" or "owner_") .. uid, function(old)
		if validRecord(old) then final = old return nil end
		final = { serial = serial, gold = S.IsGold(serial), t = os.time(), hold = hold or nil }
		return final
	end)
	if not okO or not validRecord(final) then return nil, errO end
	return final
end

-- nouveau numéro (compteur atomique) puis écrit pour ce joueur ; un numéro déjà écrit (autre serveur) est gardé
--  [Noel180] le stock est vérifié DANS l'UpdateAsync : 2 serveurs en même temps ne peuvent jamais dépasser Stock.
--  ignoreStock = true → palier DÉJÀ PAYÉ (reçu Robux sans réservation) : toujours honoré.
local function allocate(player, hold, ignoreStock)
	local uid = player.UserId
	local n, full, seen = nil, false, nil
	local okC, errC = update("counter", function(old)
		local cur = tonumber(old) or 0
		seen = cur
		full = STOCK > 0 and not ignoreStock and cur >= STOCK
		if full then n = nil return nil end
		n = cur + 1
		return n
	end)
	if okC and full then
		issuedCache, issuedAt = seen, os.clock()
		return nil, "soldout"
	end
	if okC and tonumber(errC) then n = tonumber(errC) end
	if not okC or not n then
		warn("❌ [Hammer] compteur indisponible : " .. tostring(errC))
		return nil, "error"
	end
	issuedCache, issuedAt = math.max(issuedCache or 0, n), os.clock()
	local final, errO = writeRec(uid, n, hold)
	if not final then
		warn("❌ [Hammer] écriture du propriétaire ratée (numéro " .. tostring(n) .. " perdu) : " .. tostring(errO))
		return nil, "error"
	end
	return final
end

-- [Noel180] 🔒 réserve un numéro AVANT de faire payer (coins ou Robux).
--  renvoie numéro, "owned" | "held"   ou   nil, "soldout" | "error" | "off"
function S.Reserve(player)
	if Config.Enabled == false then return nil, "off" end
	local uid = player.UserId
	if IS_DEV[uid] then return "DEV", "owned" end
	while granting[uid] do task.wait(0.1) end
	if not S.Load(uid) then return nil, "error" end
	if owners[uid] then return owners[uid].serial, "owned" end
	if holds[uid] then return holds[uid], "held" end
	granting[uid] = true
	local rec, why = allocate(player, true, false)
	granting[uid] = nil
	if not rec then return nil, why or "error" end
	holds[uid] = rec.serial
	log(("📦 %s réserve le numéro %d"):format(player.Name, rec.serial))
	return rec.serial, "held"
end
-- a déjà un marteau OU un numéro réservé (le stock épuisé ne le bloque pas)
function S.IsReserved(uid)
	return IS_DEV[uid] == true or (owners[uid] and true) or holds[uid] ~= nil
end
