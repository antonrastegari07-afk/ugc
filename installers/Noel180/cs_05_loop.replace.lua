-- [Noel180] 📦 stock du marteau relu toutes les 30 s (« X / 3000 LEFT » dans le pass)
task.spawn(function()
	while true do
		local H = hammerSvc()
		if H and type(H.Remaining) == "function" then
			local ok, left = pcall(H.Remaining, 25)
			if ok and left ~= nil and left ~= hammerLeft then
				hammerLeft = left
				for _, pl in ipairs(Players:GetPlayers()) do
					if pd(pl.UserId) then pushView(pl) end
				end
			end
		end
		task.wait(30)
	end
end)

-- ════════════════════════════════════════════════════════════════
-- 🌐 API (pour Santa et tes scripts)
