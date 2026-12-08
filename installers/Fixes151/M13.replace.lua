			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			if FireTouchInput == input then return end
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			-- [Combat C7] tout l'écran tourne la vue (côté gauche compris), SAUF le joystick et les boutons
			local anywhere = CS.Enabled ~= false and CS.MobileLookAnywhere ~= false
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			local btn = nil   -- [Fixes151] bouton de jeu sous le doigt : il pourra tourner la vue en glissant
			if pg then for _, o in ipairs(pg:GetGuiObjectsAtPosition(pos.X, pos.Y)) do
					if o:IsA("TextBox") then return end
					if o:IsA("GuiButton") then
						if Extra.lookButton(o) then btn = o; break end
						return
					end
					if anywhere and (o.Name:find("Thumbstick") or (o:FindFirstAncestor("TouchGui") and o.Name ~= "TouchControlFrame")) then return end
				end end
			if btn then
				Extra.btnLook = Extra.btnLook or {}
				Extra.btnLook[input] = { start = pos, last = pos }
				return
			end
			if RightDragInput then return end
			if not anywhere and pos.X < camera.ViewportSize.X * 0.5 then return end
