					local sp, on = camera:WorldToViewportPoint(part.Position)
					if on and sp.Z > 0 then
						-- [AimAssist164] PC : le cercle ne dépasse jamais la taille du perso à l'écran.
						--   De près : rien ne change (le perso est plus grand que le cercle). De loin : plus juste.
						if not IsMobile then allowed = math.min(allowed, Snap.BodyCapPx(sp.Z) * headScale) end
