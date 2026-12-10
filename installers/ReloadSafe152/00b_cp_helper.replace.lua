	-- [ReloadSafe152] le corps a-t-il la place au-dessus de ce sol ? (rien dans les 5 studs au-dessus des pieds,
	--   et pas de part dans laquelle les pieds seraient déjà enfoncés)
	local function cpBodyFree(x, floorY, z, params)
		local base = Vector3.new(x, floorY + 0.4, z)
		if workspace:Raycast(base, Vector3.new(0, 5.2, 0), params) then return false end
		if workspace:Raycast(base + Vector3.new(0, 5.6, 0), Vector3.new(0, -5.4, 0), params) then return false end
		return true
	end

	-- Position debout PILE sur le sol réel du checkpoint (plus jamais dans la part)
	floorTarget = function(character, part)