print("✅ ServerBrowserDisplay v5.2 chargé (GUI récupérable + anchors persistants)")
-- [ServerPanel152] téléport accepté par Roblox → « Teleporting... » sur le bouton choisi
localPlayer.OnTeleport:Connect(function(state)
	if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
		local cur = JoinUI.current
		if cur and cur.btn.Parent then cur.teleport() end
	end
end)
