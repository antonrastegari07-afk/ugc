# 🎄 Noel179 — aperçu du marteau avec les vrais effets, quête du marteau, anti-triche du marteau

Bundle : `INSTALLERS_v179` · Id : `Noel179` · **à installer PAR-DESSUS `Noel178`** (l'installeur refuse si la v178 n'est pas là).

## Ce qui change
| Demande | Ce qui change |
|---|---|
| Aperçu du pass sans les vrais effets | la page « VIEW » du marteau n'est plus une petite fenêtre 3D : la caméra part sur une **scène de Noël dans le monde** (neige, guirlande, lumières) où **ton perso** fait le rebond en boucle avec **les vrais effets du jeu** (onde de choc, cailloux, traînées, lignes de vitesse, effet « prêt », sons). Marteau normal puis doré, carte d'infos à droite, BACK / Échap pour revenir. Les contrôles sont coupés pendant l'aperçu et tout est remis en sortant |
| Pas de médaillon numéroté sur le marteau d'aperçu | `ReplicatedStorage ▸ ShockwaveHammerPreview` est refait en copiant chaque marteau **en entier** : le médaillon reste accroché (pendule) avec son numéro |
| Pas de texture réfléchissante (PBR) | la scène est dans le monde, donc la `SurfaceAppearance` (métal, rugosité, reflets) s'affiche comme sur le vrai marteau |
| Couleur du cadre de la quête | dégradé rouge Père Noël lumineux → rouge profond, contour doré (fini le vert boueux au milieu) |
| Image de récompense = l'icône du marteau | la quête montre le **vrai marteau en 3D** (en diagonale). Pour mettre une image à la place : `QUEST_SYSTEM_CONFIG ▸ C.Images ▸ Hammer = "ID"` |
| Bouton « View » vert | `ActionColor` de la quête de Noël en vert tant qu'elle n'est pas faite |
| Emoji 🔒 sur les cartes du pass | remplacé par **ton cadenas** des Playtime / Daily Rewards (`rbxassetid://132134277075459`) |
| Le marteau disparaissait en PvP | l'arène 1v1 (`tp1v1 new gestion`) mettait le marteau de côté, le serveur du marteau le redonnait, l'arène le reprenait… (et des copies revenaient à la sortie). Maintenant il **reste en PvP comme la faux**. Pour l'enlever en PvP : `HAMMER_CONFIG ▸ KeepInPvP = false` (l'arène le range et le rend à la sortie) |
| Aperçu ouvert avec un outil en main | l'outil est rangé dans le sac (pas retiré) pendant l'aperçu, puis remis en main : un clic dans la scène ne lance plus un vrai rebond. Si tu réapparais pendant l'aperçu, il se ferme tout seul |
| Mêmes Developer Products qu'Halloween | `CHRISTMAS_EVENT_CONFIG ▸ C.Robux` : Skip 1 / 3 / 5 et Reroll = les produits d'Halloween (mêmes prix). Comme Halloween est fini, `HalloweenEvent_Server` laisse ces achats au pass de Noël ; un ancien reçu qu'Halloween avait déjà appliqué reste à Halloween (rien de débloqué à Noël) |
| Anti-triche et marteau | un rebond **validé par le serveur** ouvre une marge limitée (hauteur max du rebond + 8 studs, vitesse max du rebond) pendant le vol, et seulement si le joueur tient le marteau. Le vol stationnaire, l'état « Flying », monter plus haut que le rebond ou aller plus vite que le rebond sont toujours attrapés, marteau en main ou pas |
| | le serveur n'accepte plus qu'**un seul rebond en l'air** avant de retoucher le sol (un tricheur ne peut plus enchaîner les rebonds en l'air pour voler) |

Admins : le marteau **doré avec « DEV »** sur le médaillon, donné à la connexion, était déjà dans la v178 (même liste d'admins que la faux). Attention : les admins sont dans la liste blanche de l'anti-triche, donc pour tester qu'un vol est attrapé il faut un compte qui n'est pas admin.

## Installation (Studio arrêté, barre de commande)
1. Si la v178 n'est pas encore installée : `require(game.ServerStorage.INSTALLERS_v177.Noel177)("uninstall")`, puis `require(game.ServerStorage.INSTALLERS_v178.Noel178)("check")` et `require(game.ServerStorage.INSTALLERS_v178.Noel178)()`.
2. Glisse `INSTALLERS_v179.rbxmx` dans `ServerStorage`.
3. `require(game.ServerStorage.INSTALLERS_v179.Noel179)("check")` puis `require(game.ServerStorage.INSTALLERS_v179.Noel179)()`.
4. Teste, puis publie.

## Désinstaller
`require(game.ServerStorage.INSTALLERS_v179.Noel179)("uninstall")` : remet les 8 scripts et l'ancien aperçu. Toujours désinstaller **Noel179 avant Noel178**.
