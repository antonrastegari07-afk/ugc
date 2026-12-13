# ⚡ v184 — AntiLag184 : moins de lag (PvP + serveur), anti-flood des remotes, fix RPG

## Installation (dans Studio, sur une COPIE d'abord)
```lua
require(game.ServerStorage.INSTALLERS_v184.AntiLag184)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v184.AntiLag184)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v184.AntiLag184)("uninstall")` (ou Ctrl+Z).

## 🛡️ Hackers qui font lâcher tout le monde
- **player joined 1v1** (ServerScriptService) : un seul appel du client envoyait une notif à TOUS les autres joueurs, sans limite → un tricheur pouvait inonder les 14 autres clients. Le handler ne fait plus rien (le script de zone 1v1 envoie déjà les vraies notifs join/leave).
- **1v1 notif player joined and left** (client) : même notif pour le même joueur ignorée pendant 2 s.
- **WeaponServer** : tout ce que le client relaie aux autres (style de tracer, roquette, son) est maintenant nettoyé : vrais types, valeurs bornées, max 12 points de tracer, départ près du tireur. Avant, un tricheur pouvait envoyer des tables énormes ou des valeurs folles à tout le serveur.
- **WeaponServer** : les dégâts d'une arme à explosion (RPG, lance-roquettes) doivent venir d'une roquette vraiment tirée (≤ 12 s) avec la cible près de sa trajectoire. Un vrai tir n'est jamais bloqué.
- **RemoteGuard184** (nouveau Script, ServerScriptService) : filet de sécurité. Un joueur qui envoie plus de 600 messages/s pendant 5 s d'affilée, ou plus de 6000 en une seconde, est kické (pas de ban). Un vrai joueur en envoie ~150 max. Chaque kick est écrit dans la console. Couper : `ENABLED = false`.

## ⚡ Lag PvP
- Le tag « creator » n'est plus détruit/recréé à chaque balle (3 objets envoyés à tout le monde par balle) : il est gardé et prolongé si c'est le même tireur.
- Les 6 attributs CombatLast* ne sont plus renvoyés à chaque balle, seulement quand ils changent.
- **RocketFX** / **WeaponController** : plus de messages console à chaque explosion.
- **PointsBillboardClient** : le texte des billboards cachés n'est plus recalculé chaque seconde ; il se met à jour quand le billboard réapparaît.
- Info : les billboards au-dessus de la tête sont **déjà cachés en arène** (headbillboardclient), donc ton exemple est déjà fait.

## ⚡ Lag serveur
- **missile script server** : plus de `FindPartsInRegion3(math.huge)` chaque seconde, juste un test de position par joueur.
- **MapVoteBadges** : les envois à tous sont groupés (1 toutes les 0,25 s max) et « sync » limité à 1 / 0,5 s par joueur.

## 🚀 RPG
- Cause 1 : la roquette s'arrêtait sur des parts invisibles ou sans collision (effets, zones). Elle les traverse maintenant (jusqu'à 8 re-tirs), jamais un personnage.
- Cause 2 : le serveur coupait le dégât à **150** alors que l'explosion et le chiffre affichent **200**. En arène (195 PV) la cible survivait. `MaxDamage` passe à 200 dans ServerStorage ▸ RPG ▸ new server (comme RPG_admin). Si tu voulais 150, remets 150 là ET dans l'explosion du client.

## 🐢 Lag à l'arrivée
Pas un seul coupable trouvé dans les scripts. **JoinLagProbe184** (LocalScript, admins seulement) note pendant 60 s après ton arrivée, chaque seconde : pire frame, objets ajoutés au workspace, GUI créées, données reçues, mémoire. Rejoins le jeu publié, attends 1 min, copie le résultat de la console (F9) et envoie-le moi.

## Testé
Sur une copie de ton jeu : 21 modifs dans 9 scripts + 2 nouveaux scripts, chaque ancre trouvée une seule fois, syntaxe OK partout, désinstallation qui remet tout à l'identique. Aucune nouvelle variable globale.
