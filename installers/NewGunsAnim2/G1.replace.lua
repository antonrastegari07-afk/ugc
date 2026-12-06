local FX2 = require(ReplicatedStorage:WaitForChild("WeaponSystem"):WaitForChild("WeaponFX2"))
-- [NewGunsAnim v2] animations des 3 armes animées (module absent ou en erreur = rien ne change)
local NGA = nil
pcall(function()
	local m = ReplicatedStorage.WeaponSystem:FindFirstChild("GunAnimator")
	if m then NGA = require(m) end
end)
