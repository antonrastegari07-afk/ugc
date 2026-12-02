--════════════════════════════════════════════════════════════════════════════
-- ⏳ TIMED PASSES — Pass x5 / x10 pour 30 jours   [TimedPass v1]
--    📍 Script (serveur) dans ServerScriptService (créé par l'installeur)
--
--  ⚙️ À FAIRE UNE FOIS : crée 2 Developer Products dans le Creator Dashboard
--     « x5 Points — 30 days »  à 1599 R$   et   « x10 Points — 30 days » à 3199 R$
--     puis colle leurs ID ci-dessous. Tant qu'un ID vaut 0 → option invisible, rien ne change.
--
--  RÈGLES
--   • 30 jours = 2 592 000 s de temps RÉEL, heure du serveur (aucun calcul de calendrier)
--   • racheter AJOUTE 30 jours à la fin (maximum 365 jours d'avance)
--   • jamais de renouvellement automatique (impossible de prélever un joueur)
--   • déjà le pass PERMANENT du même niveau → achat refusé AVANT le paiement ;
--     et s'il arrive quand même (autre chemin), l'abonnement ne se cumule pas avec lui
--
--  SÛRETÉ
--   • chaque achat est enregistré avec son PurchaseId dans la MÊME écriture
--     (UpdateAsync) : un reçu rejoué par Roblox ne donne JAMAIS deux fois les jours
--   • « accordé » n'est répondu à Roblox qu'APRÈS l'écriture réussie
--   • le multiplicateur passe par _G.PermBoosts.getMultiplier, lu par le script de
--     points ET par l'anti-triche (AbsoluteCap) → les deux voient la même valeur
--   • à l'achat, le plafond anti-triche reçoit en bonus PERMANENT le maximum gagnable
--     pendant ces jours → aucun faux ban quand l'abonnement se termine
--   • 0 tant que les données ne sont pas chargées (jamais de dépassement)
--════════════════════════════════════════════════════════════════════════════

local Players            = game:GetService("Players")
local RS                 = game:GetService("ReplicatedStorage")
local DSS                = game:GetService("DataStoreService")
local MPS                = game:GetService("MarketplaceService")
local ServerStorage      = game:GetService("ServerStorage")

local CONFIG = {
	PRODUCTS = {
		[5]  = { id = 0, days = 30 },   -- ⚠️ ID du produit « x5 Points — 30 days »
		[10] = { id = 0, days = 30 },   -- ⚠️ ID du produit « x10 Points — 30 days »
	},
	PERM_PASS = { [5] = 1893682680, [10] = 1891475116 },   -- gamepass permanents
	MAX_AHEAD = 365 * 86400,
	CAP_MARGIN = 1.10,                                     -- bonus de plafond = gain max × 1,1
}
local DAY = 86400

local STORE = DSS:GetDataStore("TimedPasses_v1")
-- 🆔 [TimedPass v3] tes produits « Subsciption » : IMPOSÉS ici (x5 = 3738659058, x10 = 3738659296),
--    même si d'autres ID ont été tapés plus haut (ex. le même ID copié pour les deux)
local PRODUCT_IDS_V2 = { [5] = 3738659058, [10] = 3738659296 }
for mult, id in pairs(PRODUCT_IDS_V2) do
	local p = CONFIG.PRODUCTS[mult]
	if p then
		if (tonumber(p.id) or 0) > 0 and p.id ~= id then
			warn(string.format("⏳ [TimedPass] x%d : ID %s remplacé par %d", mult, tostring(p.id), id))
		end
		p.id = id
	end
end
-- 🔎 au démarrage du serveur : nom + prix de chaque produit dans la console (pour vérifier d'un coup d'œil)
task.spawn(function()
	for _, mult in ipairs({ 5, 10 }) do
		local id = CONFIG.PRODUCTS[mult] and CONFIG.PRODUCTS[mult].id
		local ok, pi = pcall(function() return MPS:GetProductInfo(id, Enum.InfoType.Product) end)
		if ok and pi then
			print(string.format("⏳ [TimedPass] abonnement x%d → produit %d « %s » à %s R$", mult, id, tostring(pi.Name), tostring(pi.PriceInRobux)))
		else
			warn(string.format("⏳ [TimedPass] abonnement x%d → produit %s introuvable chez Roblox", mult, tostring(id)))
		end
	end
end)
local BY_PRODUCT = {}
for mult, p in pairs(CONFIG.PRODUCTS) do
	if tonumber(p.id) and p.id > 0 then BY_PRODUCT[p.id] = mult end
end
local ENABLED = next(BY_PRODUCT) ~= nil

local data = {}      -- [uid] = { e = { ["5"] = expiresAt, … } }
local loaded = {}    -- [uid] = true
local permOwned = {} -- [uid] = { [5] = bool, [10] = bool }
local lastMult = {}  -- [uid] = dernière somme annoncée

local function changedEvent()
	return ServerStorage:FindFirstChild("PermBoostChanged")
end

local function ownsPerm(uid, mult)
	local c = permOwned[uid]
	-- 🛡️ [TimedPass v2] tant qu'on ne SAIT PAS s'il a le gamepass, on le considère possédé :
	--    l'abonnement de ce niveau compte 0 → jamais cumulé avec le pass (pas de points en trop)
	if not c or c[mult] == nil then return true end
	if c[mult] then return true end
	if _G.PermBoosts and _G.PermBoosts.has then
		local ok, has = pcall(_G.PermBoosts.has, uid, mult)
		if ok and has then return true end
	end
	return false
end

-- somme des abonnements ACTIFS (un abonnement ne compte pas si le permanent du même niveau est possédé)
local function subMult(uid)
	if not loaded[uid] then return 0 end
	local d = data[uid]
	if not d or type(d.e) ~= "table" then return 0 end
	local now, total = os.time(), 0
	for k, exp in pairs(d.e) do
		local mult = tonumber(k)
		if mult and tonumber(exp) and exp > now and not ownsPerm(uid, mult) then total += mult end
	end
	return total
end

local lastActive = {}  -- [uid] = { [mult] = bool } (pour ne prévenir le registre qu'aux changements)
local function announce(uid, force)
	local total = subMult(uid)
	if not force and (lastMult[uid] or 0) == total then lastMult[uid] = total return end
	lastMult[uid] = total
	local ev = changedEvent()
	if ev then
		local perm = 0
		if _G.PermBoosts and _G.PermBoosts.getMultiplier then perm = _G.PermBoosts.getMultiplier(uid) or 0 end
		ev:Fire(uid, perm)   -- les scripts de points / anti-triche / profil se recalent
	end
	local p = Players:GetPlayerByUserId(uid)
	if p then
		local d = data[uid]
		for mult in pairs(CONFIG.PRODUCTS) do
			local exp = d and d.e and tonumber(d.e[tostring(mult)])
			p:SetAttribute("TimedPassX" .. mult, (exp and exp > os.time()) and exp or nil)
		end
	end
	if _G.MultiplierRegistry and _G.MultiplierRegistry.Note then
		local d = data[uid]
		lastActive[uid] = lastActive[uid] or {}
		for mult in pairs(CONFIG.PRODUCTS) do
			local exp = d and d.e and tonumber(d.e[tostring(mult)])
			local on = exp ~= nil and exp > os.time()
			if lastActive[uid][mult] ~= on and (on or lastActive[uid][mult] ~= nil) then
				pcall(_G.MultiplierRegistry.Note, uid, "x" .. mult, "sb", on, "sub")
			end
			lastActive[uid][mult] = on
		end
	end
end

--════════════════════════════════════════════════════════════
-- 🔗 BRANCHEMENT SUR LE MULTIPLICATEUR (sans modifier PermBoosts)
--════════════════════════════════════════════════════════════
task.spawn(function()
	local t0 = os.clock()
	while not (_G.PermBoosts and _G.PermBoosts.getMultiplier) and os.clock() - t0 < 120 do task.wait(1) end
	local PB = _G.PermBoosts
	if not PB or PB.__timedPassWrapped then return end
	PB.__timedPassWrapped = true
	local orig = PB.getMultiplier
	PB.getMultiplier = function(userId, ...)
		local base = orig(userId, ...) or 0
		local ok, extra = pcall(subMult, tonumber(userId) or 0)
		return base + ((ok and extra) or 0)
	end
	for _, p in ipairs(Players:GetPlayers()) do announce(p.UserId, true) end
end)

--════════════════════════════════════════════════════════════
-- 👥 CHARGEMENT
--════════════════════════════════════════════════════════════
local function load(p)
	local uid = p.UserId
	task.spawn(function()   -- gamepass permanents (pour ne pas cumuler)
		local c = {}
		permOwned[uid] = c
		for mult, passId in pairs(CONFIG.PERM_PASS) do
			-- [TimedPass v2] échec Roblox = « inconnu » (abonnement de ce niveau à 0) et on réessaie
			local attempt = 0
			while p.Parent and permOwned[uid] == c do
				local ok, own = pcall(function() return MPS:UserOwnsGamePassAsync(uid, passId) end)
				if ok then c[mult] = (own == true) break end
				attempt += 1
				task.wait(math.min(60, 5 * attempt))
			end
		end
		if permOwned[uid] ~= c then return end
		if loaded[uid] then announce(uid, true) end
	end)
	-- 🛡️ au join, des dizaines de scripts lisent leurs données : on attend qu'il reste de la
	--    marge (40 requêtes) pour ne jamais retarder le chargement / la sauvegarde des POINTS.
	--    Pendant l'attente, l'abonnement compte 0 (jamais trop).
	local t0 = os.clock()
	while os.clock() - t0 < 90 and p.Parent do
		local okB, bud = pcall(function() return DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync) end)
		if not okB or bud >= 40 then break end
		task.wait(2)
	end
	if not p.Parent then return end
	for attempt = 1, 5 do
		local ok, d = pcall(function() return STORE:GetAsync("tp_" .. uid) end)
		if ok then
			data[uid] = type(d) == "table" and { e = d.e, cb = tonumber(d.cb) or 0 } or { e = {}, cb = 0 }
			data[uid].e = type(data[uid].e) == "table" and data[uid].e or {}
			loaded[uid] = true
			announce(uid)
			return
		end
		task.wait(2 * attempt)
	end
	warn("⚠️ [TimedPass] lecture impossible pour " .. p.Name .. " (abonnement compté à 0 pour cette session)")
end
Players.PlayerAdded:Connect(load)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(load, p) end
Players.PlayerRemoving:Connect(function(p)
	local uid = p.UserId
	data[uid], loaded[uid], permOwned[uid], lastMult[uid], lastActive[uid] = nil, nil, nil, nil, nil
end)
MPS.PromptGamePassPurchaseFinished:Connect(function(p, passId, bought)
	if not bought then return end
	for mult, id in pairs(CONFIG.PERM_PASS) do
		if id == passId then
			permOwned[p.UserId] = permOwned[p.UserId] or {}
			permOwned[p.UserId][mult] = true
			announce(p.UserId, true)
		end
	end
end)
-- fin d'abonnement pendant la partie → recalage (vérifié toutes les 20 s)
task.spawn(function()
	while true do
		task.wait(20)
		for _, p in ipairs(Players:GetPlayers()) do announce(p.UserId) end
	end
end)

--════════════════════════════════════════════════════════════
-- 🛡️ BONUS DE PLAFOND ANTI-TRICHE
--   Le plafond = jours × multiplicateur ACTUEL. Sans bonus, à la fin d'un abonnement
--   le plafond retomberait et un joueur honnête serait banni. On ajoute donc, une fois
--   par achat, le maximum gagnable pendant ces jours. Appliqué seulement quand la fiche
--   du plafond est CHARGÉE (sinon elle serait écrasée) ; gardé en attente sinon.
--════════════════════════════════════════════════════════════
local okBridge, CapFirstJoinBridge = pcall(function() return require(game:GetService("ServerScriptService"):WaitForChild("CapFirstJoinBridge", 30)) end)
local applying = {}
local function applyCapBonus(uid)
	local d = data[uid]
	if applying[uid] or not d or (tonumber(d.cb) or 0) <= 0 then return end
	if not okBridge or not CapFirstJoinBridge or CapFirstJoinBridge.get(uid) == nil then return end
	if type(_G.AbsoluteCapAdminBonus) ~= "function" then return end
	applying[uid] = true
	local amount = d.cb
	pcall(_G.AbsoluteCapAdminBonus, uid, amount)
	local ok = pcall(function()
		STORE:UpdateAsync("tp_" .. uid, function(old)
			if type(old) ~= "table" then return nil end
			old.cb = math.max(0, (tonumber(old.cb) or 0) - amount)
			d.cb = old.cb
			return old
		end)
	end)
	if ok then print(string.format("🛡️ [TimedPass] plafond anti-triche +%d pour %d", amount, uid)) end
	applying[uid] = nil
end
task.spawn(function()
	while true do
		task.wait(3)
		for _, p in ipairs(Players:GetPlayers()) do
			if loaded[p.UserId] then pcall(applyCapBonus, p.UserId) end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) applying[p.UserId] = nil end)

--════════════════════════════════════════════════════════════
-- 💳 ACHAT (appelé par le script ProcessReceipt unique)
--════════════════════════════════════════════════════════════
_G.TimedPassReceipt = function(receiptInfo)
	local mult = BY_PRODUCT[receiptInfo.ProductId]
	if not mult then return nil end                                   -- pas un de nos produits
	local uid = receiptInfo.PlayerId
	local player = Players:GetPlayerByUserId(uid)
	-- joueur présent + données chargées + anti-triche prêt, sinon Roblox réessaiera (rien n'est perdu)
	if not player or not loaded[uid] then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local pid = tostring(receiptInfo.PurchaseId)
	local days = CONFIG.PRODUCTS[mult].days
	local duplicate, newExp, snapshot = false, nil, nil
	local ok = pcall(function()
		STORE:UpdateAsync("tp_" .. uid, function(old)
			old = type(old) == "table" and old or {}
			old.e = type(old.e) == "table" and old.e or {}
			old.tx = type(old.tx) == "table" and old.tx or {}
			if old.tx[pid] then duplicate = true ; snapshot = old ; return nil end   -- reçu déjà traité
			local now = os.time()
			local key = tostring(mult)
			local base = math.max(now, tonumber(old.e[key]) or 0)
			newExp = math.min(base + days * DAY, now + CONFIG.MAX_AHEAD)
			old.e[key] = newExp
			old.tx[pid] = now
			-- 🛡️ bonus de plafond anti-triche À APPLIQUER (appliqué dès que le plafond du joueur est chargé)
			old.cb = (tonumber(old.cb) or 0) + math.floor(mult * days * DAY * CONFIG.CAP_MARGIN)
			-- on garde les 60 derniers reçus (Roblox ne rejoue pas au-delà de quelques jours)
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
	if not ok then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if snapshot then data[uid] = { e = snapshot.e, cb = tonumber(snapshot.cb) or 0 } end
	if duplicate then
		announce(uid)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	announce(uid, true)
	print(string.format("⏳ [TimedPass] %s : x%d jusqu'au %s (reçu %s)", player.Name, mult,
		os.date("!%Y-%m-%d %H:%M UTC", newExp or 0), pid))
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

--════════════════════════════════════════════════════════════
-- 📱 INFOS POUR LE CLIENT (fenêtre de choix du shop)
--════════════════════════════════════════════════════════════
local infoFn = RS:FindFirstChild("TimedPassInfo")
if not infoFn then
	infoFn = Instance.new("RemoteFunction")
	infoFn.Name = "TimedPassInfo"
	infoFn.Parent = RS
end
local lastAsk = {}
infoFn.OnServerInvoke = function(player)
	local t = os.clock()
	if lastAsk[player] and t - lastAsk[player] < 0.5 then return nil end
	lastAsk[player] = t
	local uid = player.UserId
	local out = { enabled = ENABLED, now = os.time(), loaded = loaded[uid] == true, products = {}, active = {}, perm = {} }
	for mult, p in pairs(CONFIG.PRODUCTS) do
		local k = tostring(mult)
		out.products[k] = (tonumber(p.id) or 0) > 0 and { id = p.id, days = p.days } or nil
		local d = data[uid]
		out.active[k] = d and d.e and tonumber(d.e[k]) or nil
		-- [TimedPass v2] « connu » = gamepass vérifié ET cadeaux (PermBoosts) chargés
		local c = permOwned[uid]
		local giftsKnown = true
		if _G.PermBoosts and _G.PermBoosts.isLoaded then
			local okL, l = pcall(_G.PermBoosts.isLoaded, uid)
			giftsKnown = okL and l == true
		end
		out.known = out.known or {}
		out.known[k] = c ~= nil and c[mult] ~= nil and giftsKnown
		out.perm[k] = out.known[k] and ownsPerm(uid, mult) or false
	end
	return out
end
Players.PlayerRemoving:Connect(function(p) lastAsk[p] = nil end)

print("⏳ [TimedPass] " .. (ENABLED and "actif" or "INACTIF (mets les ID des produits dans CONFIG.PRODUCTS)"))
