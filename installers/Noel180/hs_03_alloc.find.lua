-- nouveau numéro (compteur atomique) puis écrit pour ce joueur ; un numéro déjà écrit (autre serveur) est gardé
local function allocate(player)
	local uid = player.UserId
	local n
	local okC, errC = update("counter", function(old)
		n = (tonumber(old) or 0) + 1
		return n
	end)
	if okC and tonumber(errC) then n = tonumber(errC) end
	if not okC or not n then
		warn("❌ [Hammer] compteur indisponible : " .. tostring(errC))
		return nil
	end
	local final
	local okO, errO = update("owner_" .. uid, function(old)
		if validRecord(old) then final = old return nil end
		final = { serial = n, gold = S.IsGold(n), t = os.time() }
		return final
	end)
	if not okO or not validRecord(final) then
		warn("❌ [Hammer] écriture du propriétaire ratée (numéro " .. tostring(n) .. " perdu) : " .. tostring(errO))
		return nil
	end
	return final
end
