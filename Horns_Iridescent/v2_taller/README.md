# Cornes v2 : plus grandes, posées sur la tête
Base : ton export Studio `roblox_rig_with_color_horns_on_.obj` (mesh Handle1).
- **Taille totale : 2,625 × 1,782 × 0,915 studs** (X × Y × Z).
- Chaque corne est **agrandie uniformément de 29 %** autour de sa racine (là où elle touche la tête) : mêmes proportions, motif des tranches intact, pas d'étirement.
- Cornes **rapprochées de 0,11 stud** vers la tête pour que la racine reste bien posée dessus.
- Cornes **affinées de 15 %** sans casser l'effet : chaque tranche reste un plan vertical, elle se rapproche juste de l'axe de la corne et rétrécit dans son propre plan (`thin.py`).
- Halo à la même hauteur, très légèrement réduit (−1,8 %) pour la profondeur de 0,915.
- Mêmes UV que ton fichier : ta texture s'applique sans changement. 3 986 triangles.
`before_after.png` : en haut l'original, en bas la nouvelle version. `scale.py` : paramètres (agrandissement, rapprochement).
