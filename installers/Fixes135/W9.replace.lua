		local w, h = ghostSize(id)   -- [Fixes135] même limite que dans le jeu
		return toScreen(work[id], w, h)