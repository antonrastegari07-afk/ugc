		-- [Fixes121] 🏃 3e personne : l'animation de sprint LEVAIT l'arme → plus jouée en 3e personne
		--   (Config.TPSprintAnim = false). La marche continue et l'arme est BAISSÉE en douceur par les
		--   épaules (Config.TPSprintDown degrés, voir plus bas). 1re personne : inchangé.
		local tpAnim = Config.TPSprintAnim == true
		for _, st in ipairs({ self.fp, self.tp }) do
			local isTP = (st == self.tp)
			local w = walkW
			if isTP and not tpAnim then w = math.clamp(speed / 16, 0, 1) * (aimingAny and 0.25 or 1) end
			if st.Walk then st.Walk:AdjustWeight(math.max(0.01, w), 0.15); st.Walk:AdjustSpeed(math.clamp(speed / 14, 0.6, 1.4)) end
			if st.Sprint then
				local want = sprint and (not isTP or tpAnim)
				if want and not st.Sprint.IsPlaying then st.Sprint:Play(0.2)
				elseif not want and st.Sprint.IsPlaying then st.Sprint:Stop(0.2) end
			end
		end
		local sprT = (sprint and not tpAnim) and 1 or 0
		self.sprA = (self.sprA or 0) + (sprT - (self.sprA or 0)) * math.clamp(dt * 8, 0, 1)
