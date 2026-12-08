				if eye then
					-- [Fixes150] la caméra RESTE à sa place (plus de passage à l'œil) : la croix de la lunette =
					--   le rayon du curseur, au pixel près. On cache seulement le perso (chez toi) pour qu'il ne
					--   gêne jamais la vue dans la lunette.
					SetWholeCharacterHidden(true)
