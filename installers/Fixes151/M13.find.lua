			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			if RightDragInput or FireTouchInput == input then return end
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			-- [Combat C7] tout l'écran tourne la vue (côté gauche compris), SAUF le joystick et les boutons
			local anywhere = CS.Enabled ~= false and CS.MobileLookAnywhere ~= false
			if not anywhere and pos.X < camera.ViewportSize.X * 0.5 then return end
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			if pg then for _, o in ipairs(pg:GetGuiObjectsAtPosition(pos.X, pos.Y)) do
					if o:IsA("GuiButton") or o:IsA("TextBox") then return end
					if anywhere and (o.Name:find("Thumbstick") or (o:FindFirstAncestor("TouchGui") and o.Name ~= "TouchControlFrame")) then return end
				end end
