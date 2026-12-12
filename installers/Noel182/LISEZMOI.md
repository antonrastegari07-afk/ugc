# 🦘 Noel182 — rebond armé en l'air : attendre l'impact de l'animation

Bundle : `INSTALLERS_v182` · Id : `Noel182` · **à installer PAR-DESSUS `Noel181`**.
Touche 1 script : `ShockwaveHammer_Client`.

## Ce qui change
| Avant (Noel181) | Maintenant |
|---|---|
| Clic en l'air puis sol touché AVANT l'impact de l'animation : le rebond partait tout de suite (animation coupée) | le joueur reste au sol, l'animation continue jusqu'à son impact (repère « Slam »), PUIS le rebond part. L'animation joue toujours en entier, comme un rebond au sol |

Le reste ne bouge pas : le serveur valide le rebond au moment où il part (vrai sol, fenêtre anti-triche de 3 s à partir de là), la direction est prise à ce moment-là, et le son d'atterrissage joue quand tu retombes du rebond.
Mode `"Instant"` et rebond lancé au sol : inchangés.

## Installation (Studio arrêté, barre de commande)
1. Glisse `INSTALLERS_v182.rbxmx` dans `ServerStorage`.
2. `require(game.ServerStorage.INSTALLERS_v182.Noel182)("check")` (vérifie sans rien changer)
3. `require(game.ServerStorage.INSTALLERS_v182.Noel182)()` (installe)

## Désinstaller
`require(game.ServerStorage.INSTALLERS_v182.Noel182)("uninstall")` : remet le script comme en v181. Ordre : **Noel182, puis Noel181, puis Noel180**.
