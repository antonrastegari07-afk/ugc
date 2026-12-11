-- Fonction pour animer un model entier avec PivotTo côté client
local function animerModel(model, cframeCible, duree, easingStyle, easingDir, callback)
	local depart = model:GetPivot()
	local debut = tick()

	local connection
	connection = RunService.RenderStepped:Connect(function()
		local elapsed = tick() - debut
		local t = math.clamp(elapsed / duree, 0, 1)

		-- Easing
		local tEased
		if easingDir == "In" then
			tEased = 1 - math.cos(t * math.pi / 2)
		else -- Out
			tEased = math.sin(t * math.pi / 2)
		end

		model:PivotTo(depart:Lerp(cframeCible, tEased))

		if t >= 1 then
			connection:Disconnect()
			model:PivotTo(cframeCible)
			if callback then callback() end
		end
	end)
end

-- Réception de l'animation
trapAnimate.OnClientEvent:Connect(function(piege1, piege2, pos1, pos2, cible1, cible2, vitF, vitO)
	-- Fermeture des deux pièges
	local done1, done2 = false, false

	local function checkOuverture()
		if done1 and done2 then
			task.wait(0.2)
			-- Ouverture
			animerModel(piege1, pos1, vitO, "Sine", "Out")
			animerModel(piege2, pos2, vitO, "Sine", "Out")
		end
	end

	animerModel(piege1, cible1, vitF, "Sine", "In", function()
		done1 = true
		checkOuverture()
	end)

	animerModel(piege2, cible2, vitF, "Sine", "In", function()
		done2 = true
		checkOuverture()
	end)
end)