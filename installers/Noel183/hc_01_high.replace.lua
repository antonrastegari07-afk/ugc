		task.delay((B.SlamDelay or 0.8) / 1.35 + 0.15, function() reached = true end)   -- [N182] filet si l'animation n'a pas de repère « Slam »
		do   -- [N183] cliqué HAUT (pieds à plus de AirArmWaitHeight studs du sol) : le rebond part dès l'atterrissage, sans attendre l'animation
			floorRay.FilterDescendantsInstances = { char, workspace:FindFirstChild("HammerFX_Local") }
			local feet = hrp.Size.Y / 2 + math.max(hum.HipHeight, 2)
			local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -(feet + (B.AirArmWaitHeight or 4)), 0), floorRay)
			if not hit then reached = true end
		end
