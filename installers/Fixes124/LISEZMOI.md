# v124 — Fixes124

## Installation (sur ton jeu actuel, v123 installée)

```lua
require(game.ServerStorage.INSTALLERS_v124.Fixes124)("check")
require(game.ServerStorage.INSTALLERS_v124.Fixes124)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v124.Fixes124)("uninstall")` (ou Ctrl+Z).

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **PVPmapvoting** | P1 : pendant le compte à rebours, le panneau de vote n'est rouvert **que s'il était déjà ouvert** (pour son animation de fermeture). | **Bug du vote vide bloqué** : en arrivant en arène pendant le compte à rebours (join, changement de serveur), le script **ouvrait** le panneau (vide) au lieu de le fermer, et rien ne le refermait. |
| (même script) | P2 / P4 : jamais de panneau de vote **sans map** à voter. P3 : **filet de sécurité** : si le panneau reste ouvert plus d'1 s pendant le compte à rebours, il se ferme. | Plus jamais d'écran figé, quelle que soit la cause. |
| (même script) | P5 / P6 : **round winner** réparé (détails ci-dessous). | Perso chargé à moitié et bras bizarres |
| ServerScriptService ▸ CombatSystem ▸ **CombatServer** | S1 : le modèle du gagnant garde les attaches du corps et des accessoires (`AnimationConstraint`, `RigidConstraint`). | Sur les avatars récents, les enlever détachait des morceaux. |
| StarterGui ▸ UGCshop ▸ ShopFrame ▸ **UGC SHOP GENERATOR** | U1 / U2 : nouveau tri **« My likes »** en **1ʳᵉ position** du panneau FILTER. Les UGC que le joueur a likés passent en premier, puis l'ordre normal du shop. | Demandé |
| WeaponSystem ▸ **WeaponController** | A1 : sur **mobile, console et manette**, le viseur disparaît pendant la visée **ADS** (1ʳᵉ personne). En visée épaule (mode lock), il reste, sinon on ne saurait plus où on tire. | Sur PC c'était déjà le cas. |
| ReplicatedFirst ▸ **Loading screen** | L1–L5 : nouveaux tips (vérifiés dans le code), sans répétition, sur 2 lignes si besoin, affichés 5,5 s. | Les anciens tips étaient dépassés (le boost amis +10 % n'existe plus). |

### Round winner : ce qui change

- **Perso complet** : le client attend que le modèle soit **entièrement arrivé** du serveur, puis que ses **textures et meshes** soient chargés (5 s max). La photo de l'avatar reste affichée pendant ce temps. Avant, il copiait le modèle dès qu'il commençait à arriver.
- **Bras naturels** : avant, il reprenait la pose « arme de jeu », d'où les bras tordus. Maintenant l'arme est tenue comme un outil Roblox normal (bras droit devant), avec le bras gauche le long du corps.
- **Idle** : il respire doucement (léger mouvement du corps et des bras) et **tourne lentement** sur lui-même. La caméra est fixe, perso entier de face.
- Réglages : la table `IDLE` dans PVPmapvoting (`SpinDegPerSec`, `BreathSpeed`, `BreathHeight`, `ArmSway`).

### Les nouveaux tips du chargement

1. Join our group to get +10% points forever, and unlock the Deagle in your PvP fights!
2. Invite your friends! When a new friend joins from your invite, you BOTH get 3,000 points (up to 10 friends).
3. Come back every day! Your Daily Streak, Daily Rewards and Playtime Rewards give you more and more points.
4. Roblox Premium members earn +10% points on everything they collect.
5. Spin the wheel for FREE once every 24 hours for a chance to win big rewards!
6. Reach the TOP 100 of the kills leaderboard to unlock the Mk47 Mutant!
7. Send us your feedback in Settings and get 1,000 points the first time!

## Tests

1. **Vote** : rejoins un serveur PvP pendant le compte à rebours : pas de panneau vide. Attends la fin de la manche : le vote s'ouvre normalement, puis se ferme.
2. **Round winner** : gagne une manche (2 comptes) : le perso est complet, il respire, tourne lentement et tient son arme normalement.
3. **Shop UGC** : like 2 UGC, puis FILTER ▸ « My likes » : ils sont en haut.
4. **Mobile** : vise (ADS) : le viseur disparaît. Mode lock + visée épaule : il reste.
5. **Chargement** : les nouveaux tips défilent sans se répéter.
