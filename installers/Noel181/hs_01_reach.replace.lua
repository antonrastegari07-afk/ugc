	local fall = math.max(0, -hrp.AssemblyLinearVelocity.Y)
	do   -- [N181] « au sol » = pieds sur un vrai sol (plus de marge de 12 studs), + marge de chute pour le lag
		local reach = hrp.Size.Y / 2 + math.max(h.HipHeight, 2) + 2.5
		return workspace:Spherecast(hrp.Position, 1, Vector3.new(0, -math.min(reach + fall * 0.35, 40), 0), airRay) ~= nil
	end
