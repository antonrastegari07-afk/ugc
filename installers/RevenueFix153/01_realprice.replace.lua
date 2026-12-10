local giftNotes, recentIds = {}, {}

-- [RevenueFix153] 💱 REVENU RÉEL DU CRÉATEUR
--   • PRIX DU PAYS (prix régionaux) : le joueur paie moins ET tu touches moins → on compte le prix payé.
--   • RÉDUCTION DES MEMBRES (Roblox Plus / Premium, 10 à 20 %) : Roblox la PAIE au créateur → tu touches
--     comme sans réduction → on NE la déduit PAS.
--   Dev products : le reçu Roblox (CurrencySpent) donne le prix payé. Pour un membre, s'il montre une
--     réduction en plus du prix de son pays, on remet le prix d'avant la réduction (10 % ou 20 % : on prend
--     celui qui colle au « niveau de prix » de son pays ; sans niveau connu : 10 %, le plus prudent).
--     Jamais plus que le prix catalogue.
--   Gamepass (pas de reçu) : prix catalogue × niveau de prix du pays du joueur (GetUsersPriceLevelsAsync,
--     lu à son arrivée, comme Roblox le conseille), sinon le rapport payé/catalogue de ses derniers reçus,
--     sinon le prix catalogue (comme avant). Toujours marqué « estimé » (e = 1).
--   Que des statistiques : aucun achat, aucun point, aucune récompense ne change.
local RealPrice = { level = {} }
local function loadPriceLevel(p)
	local ok, res = pcall(function() return MarketReal:GetUsersPriceLevelsAsync({ p.UserId }) end)
	if not ok or type(res) ~= "table" then return end
	for _, info in ipairs(res) do
		local okI, uid, lvl = pcall(function() return tonumber(info.UserId), tonumber(info.PriceLevel) end)
		if okI and uid == p.UserId and lvl and lvl >= 1 and lvl <= 1000 and p.Parent then
			RealPrice.level[uid] = lvl
		end
	end
end
Players.PlayerAdded:Connect(function(p) task.spawn(loadPriceLevel, p) end)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(loadPriceLevel, p) end
Players.PlayerRemoving:Connect(function(p) RealPrice.level[p.UserId] = nil end)

-- prix attendu dans le pays du joueur (nil = niveau inconnu). Roblox : jamais moins de 30 % du prix.
function RealPrice.regional(uid, catalog)
	local lvl, c = RealPrice.level[uid], tonumber(catalog) or 0
	if not lvl or c <= 0 then return nil end
	return math.clamp(math.floor(c * lvl / 1000 + 0.5), math.ceil(c * 0.3), c)
end
function RealPrice.isMember(uid)
	local pl = Players:GetPlayerByUserId(uid)
	return pl ~= nil and pl.MembershipType ~= Enum.MembershipType.None
end
-- dev product : montant à compter (prix payé, sans la réduction membre que Roblox paie)
function RealPrice.product(uid, paid, catalog)
	catalog = tonumber(catalog) or 0
	if catalog <= 0 or paid >= catalog or not RealPrice.isMember(uid) then return paid end
	local reg = RealPrice.regional(uid, catalog)
	-- le reçu est déjà au prix de son pays → aucune réduction membre dedans
	if reg and math.abs(paid - reg) <= math.max(1, catalog * 0.03) then return paid end
	local best, bestGap = paid, math.huge
	for _, d in ipairs({ 0.10, 0.20 }) do
		local before = math.floor(paid / (1 - d) + 0.5)
		if before <= catalog then
			local gap = reg and math.abs(before - reg) or d   -- sans niveau connu : 10 % (prudent)
			if gap < bestGap then best, bestGap = before, gap end
		end
	end
	return math.min(catalog, best)
end

-- rapport payé / catalogue des derniers reçus (secours pour les gamepass si le niveau est inconnu)
local PriceRatio = { user = {}, ring = {}, pos = 0 }
function PriceRatio.note(uid, paid, catalog)
	paid, catalog = tonumber(paid), tonumber(catalog)
	if not (paid and catalog and catalog > 0 and paid > 0) then return end
	local r = math.clamp(paid / catalog, 0.05, 1)
	PriceRatio.user[uid] = r
	PriceRatio.pos = PriceRatio.pos % 200 + 1
	PriceRatio.ring[PriceRatio.pos] = r
end
-- gamepass : prix du pays (réduction membre ignorée, Roblox la paie)
function RealPrice.pass(uid, catalog)
	local reg = RealPrice.regional(uid, catalog)
	if reg then return reg end
	local r = PriceRatio.user[uid]
	if not r and #PriceRatio.ring >= 5 then
		local s = 0
		for _, v in ipairs(PriceRatio.ring) do s += v end
		r = s / #PriceRatio.ring
	end
	return math.max(0, math.floor((tonumber(catalog) or 0) * (r or 1) + 0.5))
end
Players.PlayerRemoving:Connect(function(p) PriceRatio.user[p.UserId] = nil end)
