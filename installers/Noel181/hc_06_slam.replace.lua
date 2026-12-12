	-- [N181] armé en l'air puis rangé / mort / assis / nage / grimpe : annulé, la recharge est rendue
	local function cancel()
		if done then return end
		done = true
		clear()
		if cancelArmed == cancel then cancelArmed = nil end
		if tr then pcall(function() tr:Stop(0.15) end) end
		lastBounce = prevLast
		bouncing = false
		if cur.tool == tool then pcall(FX.SetReady, tool, os.clock() - lastBounce >= (B.Cooldown or 3), true) end
	end
	local function slam()
		if done then return end
		if armed and cur.tool ~= tool then cancel() return end
		if armed and not onFloor(hum) then return end   -- [N181] armé en l'air : l'impact attend un VRAI sol (collidable)
		done = true
		clear()
		if armed then   -- [N181] le serveur valide le rebond à l'atterrissage ; la recharge part de l'impact
			if cancelArmed == cancel then cancelArmed = nil end
			lastBounce = os.clock()
			if remote then remote:FireServer("Bounce", bounceDir(hum) or Vector3.zero, true) end
		end
