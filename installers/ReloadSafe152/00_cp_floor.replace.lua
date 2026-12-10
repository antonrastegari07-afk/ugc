		local hit = workspace:Raycast(top.Position + Vector3.new(0, 0.1, 0),
			Vector3.new(0, -(part.Size.Y + 12), 0), params)
		local floorY = hit and hit.Position.Y or top.Position.Y
		-- [ReloadSafe152] 🛬 checkpoint ENFONCÉ dans le décor (un sol/une plateforme plus haut que son dessus) :
		--   avant, le rayon partait de l'intérieur du sol → il ne le voyait pas → perso posé DANS le sol.
		--   Si le corps n'a pas la place, on cherche le vrai dessus du sol (2 studs max au-dessus du checkpoint ;
		--   jamais un plafond de tunnel). Rien trouvé de sûr → comme avant.
		if not cpBodyFree(top.Position.X, floorY, top.Position.Z, params) then
			local hi = workspace:Raycast(top.Position + Vector3.new(0, 6, 0),
				Vector3.new(0, -(6 + part.Size.Y + 12), 0), params)
			if hi and hi.Normal.Y >= 0.55 and hi.Position.Y <= top.Position.Y + 2
				and cpBodyFree(top.Position.X, hi.Position.Y, top.Position.Z, params) then
				floorY = hi.Position.Y
				hit = hi
			end
		end
		local pos = Vector3.new(top.Position.X, floorY + standOffset(character), top.Position.Z)
		-- 2e valeur : un VRAI sol a été trouvé → le client attendra de l'avoir chargé avant de lâcher le perso
		return CFrame.new(pos) * part.CFrame.Rotation, hit ~= nil
	end