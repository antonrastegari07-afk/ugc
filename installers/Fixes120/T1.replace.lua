-- [Fixes120] 🔥 redonne les armes à un joueur DÉJÀ en arène (même chose que pour le VIP plus bas).
--   Utilisé par la streak : en arrivant DIRECTEMENT en PvP (changement de serveur), les armes étaient
--   données avant que la streak soit chargée → les armes de streak manquaient jusqu'au prochain retour.
_G.ArenaRegiveGuns = function(userId)
	if not (_G.PlayersInArena and _G.PlayersInArena[userId]) then return end
	local p = Players:GetPlayerByUserId(userId)
	if p and p.Character then task.spawn(giveGuns, p) end
end

-- 🔄 Un admin donne / retire le VIP → la Scar apparaît ou disparaît tout de
