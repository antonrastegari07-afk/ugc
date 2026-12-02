		#spinLog > 0 and table.concat(spinLog, ", ") or "aucune"))
end

-- 🛡️ [PvPDupFix v1] UN SEUL don d'armes à la fois par joueur.
--    Un 2e appel pendant le 1er ne donne rien en double : il demande juste
--    UNE nouvelle passe à la fin (avec les infos les plus récentes).
local givingGuns, giveAgain = {}, {}
local function giveGuns(player)
	local uid = player.UserId
	if givingGuns[uid] and os.clock() - givingGuns[uid] < 20 then
		giveAgain[uid] = true
		return
	end
	givingGuns[uid] = os.clock()
	local passes = 0
	repeat
		passes += 1
		giveAgain[uid] = nil
		local ok, err = pcall(giveGunsNow, player)
		if not ok then warn("⚠️ [PvPDupFix] giveGuns : " .. tostring(err)) end
		if player.Parent then arenaDedupe(player) end
	until not giveAgain[uid] or not player.Parent or passes >= 3
	givingGuns[uid] = nil
	giveAgain[uid] = nil
end
Players.PlayerRemoving:Connect(function(p)
	givingGuns[p.UserId] = nil
	giveAgain[p.UserId] = nil
end)
