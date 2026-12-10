						if bullet then bullet:Destroy(); bullet=nil end
						-- [KillFast152] effet de kill TOUT DE SUITE, mais seulement quand c'est SÛR :
						--   le tir enlève toute la vie visible (+1 de marge pour la régénération), pas de bulle
						--   de spawn, pas de ForceField, cible pas déjà tuée par nous. Le serveur décide toujours
						--   du vrai kill et des points ; ici c'est seulement l'effet visuel. Quand le « Killed »
						--   du serveur arrive ensuite, il est « consommé » → jamais d'effet en double.
						--   Si ce n'est pas sûr → on attend le serveur comme avant.
						do
							local tc = hum.Parent
							local KP = Extra.killPred
							if not KP then KP = setmetatable({}, { __mode = "k" }); Extra.killPred = KP end
							local now = os.clock()
							if hum.Health > 0 and dmg >= hum.Health + 1 and tc and not tc:GetAttribute("SpawnShielded")
								and not tc:FindFirstChildOfClass("ForceField") and (KP[hum] or 0) < now
								and ShowKillEffect then
								KP[hum] = now + 3     -- prédit pour CETTE cible ; attend le « Killed » serveur 3 s max
								task.spawn(ShowKillEffect)
							end
						end
						local HVs = CS.HitValidation