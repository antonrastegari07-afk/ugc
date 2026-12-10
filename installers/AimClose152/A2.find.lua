						local d = (Vector2.new(sp.X, sp.Y) - cursor).Magnitude
						local score = byNear and dist or d
						if d < allowed and score < bestScore then
