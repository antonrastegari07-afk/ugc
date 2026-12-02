							table.insert(list, {
								a = it.a, an = it.an, ai = it.ai,
								p = it.p, f = it.f, s = it.s, t = it.t, rbx = it.rbx,
								pt = it.pt, rb = it.rb, mu = it.mu, pa = it.pa,   -- 🎽 [UGCTiles v1] infos par UGC
							})
						end
						if #list >= 60 then break end   -- 🎽 [UGCTiles v1] (avant 25) : tuiles légères
