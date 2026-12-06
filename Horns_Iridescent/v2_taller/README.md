# Cornes v2 : plus grandes, même épaisseur, inclinées, tranches refaites comme l'original
Base : ton export Studio `roblox_rig_with_color_horns_on_.obj` (mesh Handle1).
- **Coque (contour)** : agrandie de 45 % autour de la racine, affinée d'autant (épaisseur d'origine), inclinée de 8° vers l'extérieur.
- **Tranches recréées** à l'intérieur de la nouvelle coque, exactement comme dans l'original : plans verticaux X et Z sur la **même grille** (écart 0,0466 stud, mêmes positions de plans pour les deux cornes), à environ 0,017 stud sous la coque. Aucune tranche ne dépasse.
- **Texture** : chaque tranche lit ta texture au même endroit que la tranche d'origine correspondante (calage mesuré sur ton fichier, écart < 0,0004 en UV). Halo et coque gardent leurs UV.
- **Cornes symétriques** : la corne gauche est le miroir exact de la droite (forme, tranches et texture).
- Halo à la même hauteur, **circonférence agrandie de 15 %** (mise à l'échelle horizontale seulement : les tranches du halo restent des plans). Environ **3,0 × 1,9 × 0,915 studs**, 3 752 triangles.
`before_after.png` : en haut avant la symétrie, en bas après. Script : `rebuild.py`.
