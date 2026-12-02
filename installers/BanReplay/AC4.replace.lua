			TestLog.recordWarning(player, count, "restrict", vType, details)
			journal(okR and "sanction" or "warning", count, threshold)
			if okR and _G.BanReplay then   -- 🎬 [BanReplay v1] sanction (privation d'UGC) → preuve sauvegardée
				pcall(_G.BanReplay.SaveForBan, player,
					string.format("Privation UGC anti-cheat · %s · %d warnings", tostring(vType), count))
			end
