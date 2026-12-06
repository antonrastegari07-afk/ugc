# v117 — KillTopShowcase (Mk47 devant les classements des kills) + icônes streak

## Installation (dans la barre de commande de Studio)

La **v116 doit être installée avant** (elle fabrique le Mk47 dans ServerStorage ▸ NewGuns).

```lua
require(game.ServerStorage.INSTALLERS_v117.KillTopShowcase)("check")
require(game.ServerStorage.INSTALLERS_v117.KillTopShowcase)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v117.KillTopShowcase)("uninstall")` (ou Ctrl+Z).

## Ce que ça ajoute (aucun script existant n'est modifié)

| Ajout | Où | Pourquoi |
|---|---|---|
| Dossier `KillTopShowcase` ▸ modèle `Mk47 mutant` | ReplicatedStorage | Copie **visuelle seulement** du Mk47 (pièces visibles, pas de script, pas de son, pas de Handle). Le client en a besoin pour l'afficher. |
| LocalScript `KillTopShowcase` | StarterPlayer ▸ StarterPlayerScripts | Pose le présentoir devant chaque panneau `KillLeaderboard1/2` de chaque map PvP, et ouvre la petite fenêtre au clic du prompt. |

## Le présentoir (devant chaque panneau des kills)

- Le Mk47 est en diagonale, incliné vers le haut (28°). Il tourne sur lui-même et flotte.
- Un disque doré brille au sol, avec des particules dorées qui montent du sol.
- Il y a une petite lumière et une étiquette « 🏆 TOP 100 KILLS REWARD / MK47 MUTANT ».
- Un **ProximityPrompt** « How to unlock » (touche E) ouvre une fenêtre au style des Settings (fond sombre, bouton X rouge 3D, cartes). Elle contient :
  - le Mk47 qui tourne en 3D ;
  - comment le débloquer (être dans le TOP 100 du classement des kills : on l'a dans chaque 1v1) ;
  - le rang actuel du joueur (« You are #N » ou le nombre de kills qu'il manque) ;
  - en bas, en petit : *la Daily Streak peut aussi donner 2 armes pour toujours* (Honey Badger jour 65, Barrett jour 100). Ces infos sont lues dans StreakRewardsConfig, donc elles suivent tes changements.

**Zéro lag :**
- tout est local (rien côté serveur, aucun réseau sauf 1 appel au classement quand on ouvre la fenêtre, gardé 30 s) ;
- une seule boucle pour tous les présentoirs, avec `BulkMoveTo` ;
- l'arme ne bouge plus et les particules s'arrêtent au-delà de 160 studs ;
- le présentoir est rangé dans la map : il disparaît avec elle.

**Sécurité :**
- c'est que de l'image : aucune arme n'est donnée ;
- pièces ancrées, sans collision, sans toucher.

### Réglages

C'est le tableau `CFG` en haut du LocalScript `KillTopShowcase` :

| Réglage | Ce qu'il fait |
|---|---|
| `Front` | distance devant le panneau |
| `Height` | hauteur |
| `Length` | taille de l'arme |
| `Tilt` | inclinaison |
| `SpinSpeed` | vitesse de rotation |
| `FloatAmp` | amplitude du flottement |
| `AnimDist` | distance au-delà de laquelle l'animation s'arrête |
| `TopSize` | doit rester égal au top du classement « Kills » |

## Icônes streak (dossier `livrables/`)

| Fichier | Format |
|---|---|
| `icon_HoneyBadger.png` | 1024×1024, fond transparent, contour clair |
| `icon_Barrett.png` | 1024×1024, fond transparent, contour clair |
| `apercu_icones_rondes.png` | aperçu dans une icône ronde |

Pour les mettre :
1. Importe les 2 PNG dans Roblox (Asset Manager ▸ Images, ou Creator Hub). Note les 2 IDs.
2. Dans ReplicatedStorage ▸ **StreakRewardsConfig**, remplace l'`image` des jours **65** et **100** :
   ```lua
   [65]  = { ..., toolName = "Honeybadger",   image = "rbxassetid://TON_ID_HB",      label = "Honey Badger (Permanent)" },
   [100] = { ..., toolName = "Barrett M82A1", image = "rbxassetid://TON_ID_BARRETT", label = "Barrett M82A1 (Permanent)" },
   ```

## Tests

1. Play dans une map PvP, puis va devant le classement des kills : le Mk47 tourne, flotte, et les particules sortent du sol.
2. Appuie sur E : la fenêtre s'ouvre, le X la ferme. Vérifie ton rang et le petit texte de la streak en bas.
3. Mobile : la fenêtre se met à l'échelle de l'écran.
