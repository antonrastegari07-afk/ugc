		if r.type == "tool"   then assert(type(r.toolName) == "string", "toolName manquant jour " .. day) end
		if r.type == "perm"   then   -- [StreakUI v2]
			assert(type(r.toolName) == "string", "toolName manquant jour " .. day)
			assert(r.kind == "gun" or r.kind == "gear", "kind (gun / gear) manquant jour " .. day)
		end
