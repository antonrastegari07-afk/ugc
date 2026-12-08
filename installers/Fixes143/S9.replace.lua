			-- [Fixes143] lunette de sniper : relâcher = un tir (si on est bien dans la lunette) puis on en sort
			if Extra.holdScope() then
				local scoped = Aiming or Extra.lockAimOn
				if input.UserInputState ~= Enum.UserInputState.Cancel and scoped and not LeftButtonDown
					and MyHumanoid and MyHumanoid.Health > 0 and tool.Parent == MyCharacter then
					task.spawn(OnFire)   -- tire AVANT de sortir de la lunette (précision de la visée)
				end
				Extra.requestAim("mobile", false)
				return
			end
			if input.UserInputState == Enum.UserInputState.Cancel then return end
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			local origin, bounds = b.AbsolutePosition, b.AbsoluteSize
