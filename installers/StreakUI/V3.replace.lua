-- 🌅 [StreakUI v1] Nouveau jour PENDANT la partie : la streak monte sans devoir se reconnecter
--    (avant : il fallait quitter et revenir après minuit). 1 vérification / minute, très léger.
task.spawn(function()
	while true do
		task.wait(60)
		for _, player in ipairs(Players:GetPlayers()) do
			local rec = flameData[player.UserId]
			if rec and rec.lastDate ~= "" and not claimLock[player.UserId] then
				local today = os.date("!%Y-%m-%d", os.time() + (rec.tzOffset or 0))
				if today ~= rec.lastDate then
					local ok = pcall(flameProcessLogin, player)
					if ok then syncToClient(player) end
				end
			end
		end
	end
end)

game:BindToClose(function()
