	-- ════════════════════════════════════════════════════════
	-- [NewGunsAnim v1] 🔒 MUNITIONS VÉRIFIÉES PAR LE SERVEUR
	-- Seulement les armes qui donnent cfg.ServerAmmo (les nouvelles armes de
	-- ServerStorage ▸ NewGuns). Tes anciennes armes ne changent pas.
	--   • chaque tir (« Flash ») coûte 1 balle au chargeur du serveur ;
	--   • chaque dégât doit venir d'un vrai tir récent (crédit de tir) ;
	--   • le rechargement doit être annoncé (« ReloadStart ») et durer assez.
	-- Marge large (lag) : un joueur normal n'est jamais bloqué, un tricheur
	-- ne peut ni tirer sans fin ni envoyer des dégâts sans tirer.
	-- ════════════════════════════════════════════════════════
	local SA = (type(cfg.ServerAmmo) == "table" and not isExplosive) and cfg.ServerAmmo or nil
	local ammo = nil
	if SA then
		ammo = {
			size = math.max(1, math.floor(tonumber(SA.ClipSize) or 1)),
			clip = math.max(1, math.floor(tonumber(SA.ClipSize) or 1)),
			spare = math.max(0, math.floor(tonumber(SA.SpareAmmo) or 0)),
			credit = 0, lastV = nil, vHits = 0, reloadAt = nil, lastShotAt = -10,
		}
	end
	local function ammoSettle()
		if not ammo or not ammo.reloadAt then return end
		local el = os.clock() - ammo.reloadAt
		if SA.Style == "Shell" then
			-- cartouche par cartouche : ce qui a eu le temps d'entrer (marge 40 %)
			local per = math.max(0.05, (tonumber(SA.TimePerShell) or 0.5) * 0.6)
			local n = math.min(math.floor(el / per), ammo.size - ammo.clip, ammo.spare)
			if n > 0 then ammo.clip += n; ammo.spare -= n end
			ammo.reloadAt = nil
		elseif el >= math.max(0.1, (tonumber(SA.ReloadTime) or 1) * 0.7) then
			local n = math.min(ammo.size - ammo.clip, ammo.spare)
			if n > 0 then ammo.clip += n; ammo.spare -= n end
			ammo.reloadAt = nil
		end
		-- (chargeur : trop tôt → on garde le rechargement en cours, il comptera dès que le temps est passé)
	end

	Receiver.OnServerEvent:Connect(function(player, action, ...)
