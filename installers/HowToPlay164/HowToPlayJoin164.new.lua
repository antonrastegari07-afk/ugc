-- [HowToPlay164] 🚪 dit au client COMMENT le joueur est arrivé (seul le serveur peut le savoir) :
--   attribut JoinedByTeleport = false → il vient de lancer le jeu (il est là) ;
--                             = true  → arrivé par un téléport (reload AFK, changement de serveur…) :
--   pas de panneau pub tant qu'il n'a pas fait une vraie action (sécurité des pubs).
--   Un seul attribut par joueur, à l'arrivée. Rien d'autre.
local Players = game:GetService("Players")

local function onJoin(p)
	local ok, jd = pcall(function() return p:GetJoinData() end)
	local teleported = ok and type(jd) == "table" and jd.SourcePlaceId ~= nil
	p:SetAttribute("JoinedByTeleport", teleported == true)
end
Players.PlayerAdded:Connect(onJoin)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onJoin, p) end
