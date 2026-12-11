local applied = setmetatable({}, { __mode = "k" })   -- [frame] = { size, pos } posés par nous

-- [HudTop168] compactage des boutons du haut (TopBarGui) quand le bloc du haut manque de place :
--   0 = normal · 1 = How To Play devient un rond « ? » · 2 = + la série devient un rond (icône seule).
--   Remis à 0 quand la taille de l'écran change (rotation, fenêtre), puis remonté seulement si besoin.
--   Le script des boutons du haut répond avec l'attribut « HudCompactApplied » → nouvelle mise en page.
local HT = { level = 0, key = nil }
function HT.gui()
	local tb = playerGui:FindFirstChild("TopBarGui")
	return (tb and tb:IsA("LayerCollector")) and tb or nil
end
function HT.set(lv)
	HT.level = lv
	local tb = HT.gui()
	if tb and tb:GetAttribute("HudCompact") ~= lv then tb:SetAttribute("HudCompact", lv) end
end
function HT.screen(VW, VH)
	local key = math.floor(VW) .. "x" .. math.floor(VH)
	if HT.key ~= key then
		HT.key = key
		HT.set(0)
	else
		local tb = HT.gui()
		if tb and (tb:GetAttribute("HudCompact") or 0) ~= HT.level then HT.set(HT.level) end
	end
end
function HT.maxed()
	local tb = HT.gui()
	return HT.level >= 2 or not (tb and tb:GetAttribute("HudCompactReady") == true)
end
function HT.after(k, minScale)
	if k >= minScale or HT.level >= 2 then return end
	local tb = HT.gui()
	if tb and tb:GetAttribute("HudCompactReady") == true then HT.set(HT.level + 1) end
end