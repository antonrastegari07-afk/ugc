		for _, st in ipairs({ self.fp, self.tp }) do
			if st.Walk then st.Walk:AdjustWeight(math.max(0.01, walkW), 0.15); st.Walk:AdjustSpeed(math.clamp(speed / 14, 0.6, 1.4)) end
			if st.Sprint then
				if sprint and not st.Sprint.IsPlaying then st.Sprint:Play(0.2)
				elseif not sprint and st.Sprint.IsPlaying then st.Sprint:Stop(0.2) end
			end
		end
