		local hit = workspace:Raycast(top.Position + Vector3.new(0, 0.1, 0),
			Vector3.new(0, -(part.Size.Y + 12), 0), params)
		local floorY = hit and hit.Position.Y or top.Position.Y
		local pos = Vector3.new(top.Position.X, floorY + standOffset(character), top.Position.Z)
		return CFrame.new(pos) * part.CFrame.Rotation
	end