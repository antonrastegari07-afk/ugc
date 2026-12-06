local acc, check = 0, 0
-- [Fixes117] rafale de flocons LIMITÉE : au plus 1 toutes les 3 s.
-- Avant : tourner sur soi-même faisait une rafale à chaque demi-tour → les flocons s'empilaient.
local lastBurst = -math.huge
local function burst()
	if not S.em then return end
	local now = os.clock()
	if now - lastBurst < 3 then return end
	lastBurst = now
	S.em:Emit(math.floor(S.rate * 4))
end
