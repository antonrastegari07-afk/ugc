			elseif action == "Killed" then
				-- [KillFast152] si l'effet a déjà été montré en avance pour ce kill → on ne le rejoue pas
				--   (le serveur envoie maintenant la cible tuée → on compare la bonne cible)
				local KP, victim = Extra.killPred, d[1]
				if KP and victim and (KP[victim] or 0) >= os.clock() then
					KP[victim] = nil
				else
					ShowKillEffect()
				end