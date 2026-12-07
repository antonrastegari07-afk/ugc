function M.SetActionsBlocked(b) actionsBlocked = b and true or false end
-- [Fixes121] 🖱️ FENÊTRE OUVERTE EN MODE LOCK (script CursorFreeUI) : curseur libre.
--   Pendant ce temps : pas de tir / visée (un clic dans la fenêtre ne tire pas), la souris ne
--   tourne plus la caméra ; et 0,1 s après la fermeture, le 1er mouvement (saut du re-lock) est ignoré.
local uiFree, uiFreeEnd = false, 0
if LocalPlayer then
	uiFree = LocalPlayer:GetAttribute("UICursorFree") == true
	LocalPlayer:GetAttributeChangedSignal("UICursorFree"):Connect(function()
		local v = LocalPlayer:GetAttribute("UICursorFree") == true
		if uiFree and not v then uiFreeEnd = os.clock() end
		uiFree = v
	end)
end
function M.UICursorFree() return uiFree end
function M.UIMouseBlocked() return uiFree or (os.clock() - uiFreeEnd) < 0.1 end
function M.AreActionsBlocked() return actionsBlocked or uiFree end
