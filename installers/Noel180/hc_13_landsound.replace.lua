			-- [Noel180] son d'atterrissage SEULEMENT à la fin d'un rebond du marteau (jamais un saut normal, une chute, une marche)
			if new == Enum.HumanoidStateType.Landed and cur.tool == tool and landArmed
				and os.clock() - landArmed > 0.15 and os.clock() - landArmed < 6 then
				landArmed = nil
				local h = tool:FindFirstChild("Handle")
				if h then FX.Sound("Land", h) end
			elseif new == Enum.HumanoidStateType.Swimming or new == Enum.HumanoidStateType.Climbing
				or new == Enum.HumanoidStateType.Seated or new == Enum.HumanoidStateType.Dead then
				landArmed = nil
			end
