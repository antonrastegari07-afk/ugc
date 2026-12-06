		if r.type == "perm" and r.kind == kind and rec.claimedSet[day] and s >= day then out[r.toolName] = true end
	end
	return out
