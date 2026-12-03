		local animGen = 0
		local function applyAnims(f, t)
			if not animator then return end
			if animGen ~= rigGen then   -- [BanReplay v3] nouveau corps → on recharge les animations dessus
				animGen = rigGen
				table.clear(tracks) ; table.clear(animCache)
			end
