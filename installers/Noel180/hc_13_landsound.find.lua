			-- [Noel178] son d'atterrissage, marteau en main
			if new == Enum.HumanoidStateType.Landed and cur.tool == tool then
				local h = tool:FindFirstChild("Handle")
				if h then FX.Sound("Land", h) end
			end
