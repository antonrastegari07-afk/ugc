			WeaponGui = hud:Clone()
			-- [Fixes120] panneau marqué avec son arme : un panneau orphelin (arme disparue sans être
			-- rangée) est supprimé ici ET par ArenaViewKeeper → plus de panneaux qui s'empilent
			WeaponGui:SetAttribute("WeaponHud", true)
			do
				local ov = Instance.new("ObjectValue"); ov.Name = "OwnerTool"; ov.Value = tool; ov.Parent = WeaponGui
				for _, g in ipairs(MyPlayer.PlayerGui:GetChildren()) do
					if g ~= WeaponGui and g:GetAttribute("WeaponHud") == true then g:Destroy() end
				end
			end
			WeaponGui.Parent = MyPlayer.PlayerGui
