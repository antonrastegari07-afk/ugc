	-- 🛡️ [Audit v1] verrou : extraCheck peut attendre (IsInGroup, DataStore). Sans verrou, 3 appels
	--    dans la même seconde passaient tous le contrôle 24 h avant qu'il soit noté → 3 récompenses.
	_G.__questClaiming = _G.__questClaiming or {}
	local lockKey = userId .. ":" .. questName
	if _G.__questClaiming[lockKey] then return end
	_G.__questClaiming[lockKey] = true
	local extraOk = true
	if extraCheck then
		local okX, resX = pcall(extraCheck)
		extraOk = okX and resX == true
	end
	_G.__questClaiming[lockKey] = nil
	if not extraOk then return end
	if not player.Parent then return end
	do   -- re-vérifie le cooldown APRÈS l'attente (un autre appel a pu réclamer entre-temps)
		local again = AntiExploit.questHistory[userId] and AntiExploit.questHistory[userId][questName]
		if again and (os.time() - again) < AntiExploit.CONFIG.QUEST_MIN_COOLDOWN then return end
	end
