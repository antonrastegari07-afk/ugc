# Cornes v2 : plus grandes, même épaisseur, inclinées vers l'extérieur
Base : ton export Studio `roblox_rig_with_color_horns_on_.obj` (mesh Handle1).
- Cornes **agrandies de 45 %** autour de leur racine, puis **affinées d'autant** : la longueur grandit mais l'épaisseur reste celle de l'original. Chaque tranche reste un plan plat (effet de couleur intact).
- Cornes **inclinées de 8° vers l'extérieur** autour de leur racine.
- Halo à la même hauteur (légèrement réduit, −1,8 %).
- Taille : environ **3,0 × 1,9 × 0,915 studs**. Mêmes UV que ton fichier, 3 986 triangles.
Scripts : `scale.py`, `thin.py`, `rotate.py`, `export_tpl.py` (export avec le gabarit de ton FBX d'origine).
