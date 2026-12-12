	return workspace:Spherecast(hrp.Position, 1, Vector3.new(0, -math.min(12 + fall * 0.35, 60), 0), airRay) ~= nil   -- [Noel180]
