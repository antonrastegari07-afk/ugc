# 👥 v154 — PlayerCount154 : compteur de joueurs + statut AFK FIABLE

Remplace **PlayerCount152**. Il utilise les **mêmes données** : l'historique de l'onglet « 👥 En ligne » continue.

## Installation (une ligne à la fois)
```lua
require(game.ServerStorage.INSTALLERS_v152.PlayerCount152)("uninstall")
```
```lua
require(game.ServerStorage.INSTALLERS_v154.PlayerCount154)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v154.PlayerCount154)("uninstall")` (ou Ctrl+Z).

## Créés / modifiés
- **Créé : ServerScriptService ▸ PlayerCount154** (Script) : le compteur, comme la 152, et le statut AFK.
- **Créé : StarterPlayerScripts ▸ PresenceIdle154** (LocalScript) : détecte les vraies actions du joueur.
- **Modifié : Admin client** : onglet « 👥 En ligne », comme la 152.

## Le statut AFK (attribut `IdleAFK` du joueur, décidé par le serveur)
- **AFK =**
  - 2 min sans **vraie action** ;
  - **ou** arrivé par un **reload AFK**, tant qu'il n'a rien touché : il est AFK **dès l'arrivée**, jusqu'à preuve du contraire.
- **Vraie action :** touche, clic, doigt sur l'écran, molette, bouton de manette, stick poussé franchement, souris bougée d'au moins 30 px.
- **Ne compte pas :** le focus de la fenêtre, un micro-mouvement de souris, un stick qui dérive, les capteurs du téléphone.
- **Contrôles en plus :**
  - si Roblox lui-même dit « inactif » (`Player.Idled`), le joueur passe AFK ;
  - téléphone ou tablette : app mise en arrière-plan → AFK tout de suite ;
  - **plus aucun message perdu :** la 152 jetait un « je reviens » envoyé moins de 2 s après « je suis AFK », et le joueur restait AFK à tort. Maintenant, le dernier état est appliqué après les 2 s ;
  - le client et le serveur se recalent tout seuls s'ils ne sont pas d'accord.
- **Changement de serveur** (panel serveurs) : le joueur est aussi AFK à l'arrivée, mais repasse « actif » à sa première action, en quelques secondes.
- **Limite :** un auto-clicker ou une macro anti-AFK fait de vraies actions, donc le joueur compte comme actif. Roblox a la même limite.

## À tester (en jeu publié, car le reload AFK ne marche pas dans Studio)
1. **Après un reload AFK :** le joueur arrive AFK (`IdleAFK` = true dans ses attributs, onglet 💤 de l'admin panel), sans panneaux pub dans le How to Play. Touche une touche : il repasse actif.
2. **Dans Studio :** ne touche à rien pendant 2 min → `IdleAFK` = true. Bouge la souris franchement → l'attribut disparaît.
