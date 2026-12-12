	DV.cineMod = M
	M.LoadTrack = DV.loadTrackFor          -- le module charge ses animations (livre tenu) avec nos IDs
	return M
end
-- [SantaQuest172] chaque chaîne a ses cinématiques : Santa → SantaQuestClient ▸ SantaCinematics (le sapin qui s'illumine)
function DV.cineFor(s)
	if not (s and s.profile and s.profile.Chain == "Santa") then return DV.cinematics() end
	if DV.santaCine then return DV.santaCine end
	local holder = playerGui:FindFirstChild("SantaQuestClient")
	local mod = holder and holder:FindFirstChild("SantaCinematics")
	if not mod then return nil end
	local ok, M = pcall(require, mod)
	if not ok then warn("[NpcDialog] SantaCinematics : " .. tostring(M)) return nil end
	DV.santaCine = M
	return M
end