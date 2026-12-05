	maybeResetCycle(rec)
	flamePushAttribs(player, rec)   -- [StreakUI v7] la streak est envoyée AVANT la sauvegarde (qui peut être lente)
	flameSaveSync(userId)
end
