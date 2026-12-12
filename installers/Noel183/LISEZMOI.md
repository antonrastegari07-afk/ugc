# 🦘 Noel183 — rebond armé en l'air : selon la hauteur du clic

Bundle : `INSTALLERS_v183` · Id : `Noel183` · **à installer PAR-DESSUS `Noel182`**.
Touche 2 scripts : `HAMMER_CONFIG` (1 ligne ajoutée avant `return C`) et `ShockwaveHammer_Client`.

## Ce qui change
| Clic en l'air (mode Landing) | Comportement |
|---|---|
| Cliqué **haut** : pieds à plus de `AirArmWaitHeight` studs du sol (haut d'un saut, chute) | le rebond part **dès l'atterrissage**, sans attendre la fin de l'animation |
| Cliqué **près du sol** : pieds à moins de `AirArmWaitHeight` studs | comme Noel182 : le joueur reste au sol, l'animation se finit, puis le rebond part |

Réglage dans `HAMMER_CONFIG` : `C.Bounce.AirArmWaitHeight = 4` (studs, mesuré sous les pieds au moment du clic, seulement le sol qui collisionne).

Inchangé : le serveur valide le rebond au moment où il part (vrai sol, fenêtre anti-triche de 3 s à partir de là), la direction est prise à ce moment-là, le son d'atterrissage joue quand tu retombes du rebond. Mode `"Instant"` et rebond au sol : inchangés.

## Installation (Studio arrêté, barre de commande)
1. Glisse `INSTALLERS_v183.rbxmx` dans `ServerStorage`.
2. `require(game.ServerStorage.INSTALLERS_v183.Noel183)("check")` (vérifie sans rien changer)
3. `require(game.ServerStorage.INSTALLERS_v183.Noel183)()` (installe)

## Désinstaller
`require(game.ServerStorage.INSTALLERS_v183.Noel183)("uninstall")` : remet les 2 scripts comme en v182. Ordre : **Noel183, Noel182, Noel181, puis Noel180**.
