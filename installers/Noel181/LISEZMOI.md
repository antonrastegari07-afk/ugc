# 🦘 Noel181 — rebond du marteau : clic en l'air, rebond à l'atterrissage, direction au moment du rebond

Bundle : `INSTALLERS_v181` · Id : `Noel181` · **à installer PAR-DESSUS `Noel180`**.
Touche 3 scripts : `HAMMER_CONFIG`, `ShockwaveHammer_Server`, `ShockwaveHammer_Client`.

## Ce qui change
| Demande | Ce qui change |
|---|---|
| Clic en l'air | l'animation du rebond joue **tout de suite**, puis attend en pause. Le rebond (poussée, onde de choc, effets, son) part quand tu touches un **vrai sol** (les parts CanCollide off ne comptent pas). Plus aucune poussée en plein vol |
| Garder l'ancien rebond en l'air | nouvelle ligne dans `HAMMER_CONFIG` : `C.Bounce.AirBounceMode = "Landing"`. Mets `"Instant"` pour l'ancien rebond en plein vol (v178), ou `"Off"` pour interdire le clic en l'air. Cette ligne passe avant `AirBounce` dans Bounce, peu importe ce que tu y as mis |
| Direction du rebond | choisie **au moment du rebond** (l'impact), plus au clic. Rien d'appuyé à l'impact = rebond tout droit |
| Serveur | refuse tout rebond en l'air (sauf mode `"Instant"`, 1 fois avant de retoucher le sol). « Au sol » = pieds sur un vrai sol, avec une marge selon la vitesse de chute pour le lag (avant : 12 studs) |
| Recharge | en mode Landing, elle repart de l'impact. Un seul rebond armé à la fois |
| Annulation | marteau rangé, mort, assis, nage, grimpe, ou plus de `C.Bounce.AirArmMax` secondes (8) sans toucher le sol : le rebond armé s'annule et la recharge est rendue |

## Installation (Studio arrêté, barre de commande)
1. Glisse `INSTALLERS_v181.rbxmx` dans `ServerStorage`.
2. `require(game.ServerStorage.INSTALLERS_v181.Noel181)("check")` (vérifie sans rien changer)
3. `require(game.ServerStorage.INSTALLERS_v181.Noel181)()` (installe)
4. Teste, publie.

Tes réglages de `HAMMER_CONFIG` ne sont pas touchés : 2 lignes sont ajoutées juste avant `return C`.
Si tu as déjà collé à la main la ligne « reach » du serveur ou changé `AirBounce`, c'est accepté tel quel.
Si tu as collé à la main les 13 remplacements Noel181 du client et du serveur, remets ces 2 scripts comme en v180 avant le check, sinon il refuse (rien n'est modifié).

## Désinstaller
`require(game.ServerStorage.INSTALLERS_v181.Noel181)("uninstall")` : remet les 3 scripts comme en v180. Toujours désinstaller **Noel181 avant Noel180**.
