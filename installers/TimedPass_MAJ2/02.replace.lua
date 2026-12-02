local function ownsPerm(uid, mult)
	local c = permOwned[uid]
	-- 🛡️ [TimedPass v2] tant qu'on ne SAIT PAS s'il a le gamepass, on le considère possédé :
	--    l'abonnement de ce niveau compte 0 → jamais cumulé avec le pass (pas de points en trop)
	if not c or c[mult] == nil then return true end
	if c[mult] then return true end
