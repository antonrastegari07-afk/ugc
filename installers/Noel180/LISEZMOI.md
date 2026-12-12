# 🎄 Noel180 — stock limité du marteau, rebond hors zones, son d'atterrissage, Skip Tier sans attente

Bundle : `INSTALLERS_v180` · Id : `Noel180` · **à installer PAR-DESSUS `Noel179`** (ton jeu actuel, gammeee).

## Ce qui change
| Demande | Ce qui change |
|---|---|
| Stock limité de 3000 marteaux | `HAMMER_CONFIG` : 3 lignes ajoutées juste avant `return C` (`C.Stock = 3000`, `C.ShowStock`, `C.SoldOutText`). **Tes réglages (sons, animations, force…) ne sont pas touchés.** Les marteaux déjà donnés comptent dans les 3000, les DEV des admins jamais. `C.Stock = 0` = illimité |
| Pas de dépassement entre serveurs | le stock est vérifié dans l'UpdateAsync du compteur `ShockwaveHammer_v1 ▸ counter` : deux serveurs en même temps ne passent jamais 3000 |
| Rien de pris si c'est épuisé | un numéro est **réservé avant** de retirer les coins (achat du palier) ou de demander les Robux (Skip Tier). Épuisé → « The Shockwave Hammer is sold out! », rien n'est retiré. Un achat Robux déjà payé est toujours honoré. La réservation est sous une clé à part (`hold_<id>`) : un ancien serveur ne la prend jamais pour un marteau |
| Affichage dans le pass | sous la carte du marteau : « 1,234 / 3,000 LEFT! », puis « SOLD OUT » (bouton gris). La page VIEW affiche la même chose. Le Skip Tier s'arrête avant un marteau épuisé. Relu toutes les 30 s |
| Rebond sur des parts CanCollide off | client (`ShockwaveHammer_Client`), vérif du serveur (`ShockwaveHammer_Server`) et effets au sol (`HammerFX`) ne comptent plus que les parts qui collisionnent : tes zones ne font plus rebondir ni ne rechargent le rebond en l'air |
| Son d'atterrissage | joue **seulement** quand tu retombes d'un rebond du marteau. Jamais après un saut normal, une chute ou une marche |
| Skip Tier / Reroll en retard (90 s) | `HalloweenEvent_Server` n'attend plus 90 s une sauvegarde qu'il ne charge plus ; `ChristmasEvent_Server` attend aussi les points avant d'appliquer un Skip |

## Installation (Studio arrêté, barre de commande)
1. Glisse `INSTALLERS_v180.rbxmx` dans `ServerStorage`.
2. `require(game.ServerStorage.INSTALLERS_v180.Noel180)("check")` (vérifie sans rien changer)
3. `require(game.ServerStorage.INSTALLERS_v180.Noel180)()` (installe)
4. Teste, publie, puis **« Migrate to latest update »** : les serveurs encore sur l'ancien code ne vérifient pas le stock.

Le correctif du Skip Tier collé à la main (ChristmasEvent_Server et HalloweenEvent_Server) est accepté tel quel : pas besoin de l'enlever. Si tu as collé à la main d'autres remplacements Noel180, remets ces scripts comme avant, sinon le check refuse ou saute le script.

## Désinstaller
`require(game.ServerStorage.INSTALLERS_v180.Noel180)("uninstall")` : remet les 7 scripts comme avant. Toujours désinstaller **Noel180 avant Noel179**.
