-- [StreakUI v5] installeur unique (voir StreakUI_PERM)
-- [StreakUI v2] utilisé par la streak : redonne les outils de gamepass après le retrait d'un objet de streak
_G.GamepassToolsSync = function(player)
	if player and player.Parent then task.spawn(sync, player, false) end
end

print("✅ GamepassTools chargé (outils de gamepass, un seul script)")
