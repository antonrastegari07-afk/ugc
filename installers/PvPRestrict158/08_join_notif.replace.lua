-- [PvPRestrict158] « joined the 1v1 PVP » ne s'affiche plus au simple clic : seulement quand le SERVEUR t'a
--   vraiment mis en arène (attribut InArena → true dans les 5 s). Restreint / refusé / déjà en arène → rien.
--   Spam du bouton → une seule attente à la fois, donc une seule notif.
local joinWait = nil
button.MouseButton1Click:Connect(function()
	if joinWait or localPlayer:GetAttribute("InArena") == true then return end
	local done, conn = false, nil
	local function finish()
		done = true
		if conn then conn:Disconnect() end
		if joinWait == conn then joinWait = nil end
	end
	conn = localPlayer:GetAttributeChangedSignal("InArena"):Connect(function()
		if done or localPlayer:GetAttribute("InArena") ~= true then return end
		finish()
		createNotif(localPlayer.Name, localPlayer.UserId, true) -- affiche pour toi
	end)
	joinWait = conn
	task.delay(5, function() if not done then finish() end end)
end)