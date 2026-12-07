					m = m * CFrame.Angles(0, 0, mo.slide * 0.5)   -- slide : l'arme penche
				end
				-- [Fixes121] 🏃 sprint : arme + bras BAISSÉS en douceur (les 2 épaules tournent autour du
				--   même axe → l'arme reste dans les mains)
				local sa = self.sprA or 0
				if mo and sa > 0.001 then
					m = m * CFrame.Angles(math.rad(Config.TPSprintDown or 35) * sa, 0, 0)
				end
