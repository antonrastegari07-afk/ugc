-- [Noel180] 📦 marteau en STOCK LIMITÉ (HAMMER_CONFIG ▸ Stock, géré par ShockwaveHammer_Server)
local hammerLeft = nil          -- marteaux restants (relu toutes les 30 s) ; nil = inconnu ou illimité
local hammerOldWarned = false
local function hammerSvc() return _G.ShockwaveHammer end
local function isHammerTier(tier)
	return tier ~= nil and table.find(toolsOf(tier.Reward, {}), "ShockwaveHammer") ~= nil
end
local function hammerMine(uid)
	local H = hammerSvc()
	return H ~= nil and type(H.IsReserved) == "function" and H.IsReserved(uid) == true
end
local function hammerSoldOutText()
	local H = hammerSvc()
	return (H and H.SoldOutText) or "The Shockwave Hammer is sold out!"
end
-- réserve un numéro AVANT de faire payer : true = ok ; false, message = refusé (épuisé ou DataStore indisponible)
local function reserveHammer(player)
	local H = hammerSvc()
	if not H then return false, "Try again in a moment." end
	if type(H.Reserve) ~= "function" then
		if not hammerOldWarned then
			hammerOldWarned = true
			warn("⚠️ [ChristmasEvent] ShockwaveHammer_Server est l'ancien : stock du marteau NON vérifié (remplace-le)")
		end
		return true
	end
	local ok, serial, why = pcall(H.Reserve, player)
	if not ok then warn("⚠️ [ChristmasEvent] réservation du marteau : " .. tostring(serial)) return false, "Try again in a moment." end
	if serial then
		local okL, left = pcall(H.Remaining, 30)
		if okL and left ~= nil then hammerLeft = left end
		return true
	end
	if why == "soldout" then hammerLeft = 0 return false, hammerSoldOutText() end
	return false, "Try again in a moment."
end
local function hammerView(uid)
	local H = hammerSvc()
	if not H or type(H.Stock) ~= "function" or H.ShowStock == false then return nil end
	local stock = H.Stock()
	if not stock or stock <= 0 then return nil end
	return { stock = stock, left = hammerLeft, mine = hammerMine(uid), text = hammerSoldOutText() }
end

-- remet tous les tools des paliers achetés (au spawn ; jamais en arène : giveGuns vide le sac)
