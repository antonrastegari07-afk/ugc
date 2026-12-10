			if wasAlive and hum.Health <= 0 then
				-- [KillFast152] on envoie aussi la cible tuée : le client sait si l'effet a déjà été montré
				Receiver:FireClient(attacker, "Killed", hum)