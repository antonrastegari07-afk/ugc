# v120 — Fixes120 (8 corrections)

## Installation

À installer **sur ton jeu actuel** (celui avec Fixes117/118/119 + ChatTips déjà installés).

```lua
require(game.ServerStorage.INSTALLERS_v120.Fixes120)("check")
require(game.ServerStorage.INSTALLERS_v120.Fixes120)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v120.Fixes120)("uninstall")` (ou Ctrl+Z).
Sauvegarde : `ServerStorage ▸ BACKUP_Fixes120_v1`.

## Scripts modifiés et pourquoi

| # | Script | Modif | Pourquoi |
|---|---|---|---|
| 1 | StarterPlayerScripts ▸ **ArenaViewKeeper** | K1–K5 : en vue lock **sans arme**, le perso est réaffiché à chaque image **juste après** la caméra de Roblox. | Avant, la caméra le cachait et le script le réaffichait toutes les 0,5 s, d'où le **clignotement**. Maintenant, la petite boucle n'existe que dans ce mode : elle est branchée et débranchée toute seule. |
| 2 | ServerScriptService ▸ **UGCLiveFeedServer** | U1–U5 : chaque redeem garde son **heure**, et la liste est **triée** (le plus récent en haut). | Les redeems venant des autres serveurs arrivaient en haut, puis la synchro les remettait ailleurs, donc ils **changeaient de place**. Les anciens redeems sans heure restent en bas. |
| 3 | ServerScriptService ▸ **tp1v1 new gestion** | T1 : nouvelle fonction `_G.ArenaRegiveGuns`. | Elle sert à redonner les armes d'arène à un joueur. |
| 3 | ServerScriptService ▸ **Streak system (+rewards)** | S1 : une fois la streak chargée, si le joueur est déjà en arène et qu'il lui manque une arme de streak, on lui redonne ses armes. | En arrivant **directement** en PvP (changement de serveur), l'arène donnait les armes **avant** que la streak soit chargée, environ 3 s après. |
| 4 | ReplicatedStorage ▸ WeaponSystem ▸ **WeaponController** | W3 : donne au GunAnimator les mouvements calculés pour toutes les armes (saut, atterrissage, strafe, slide). | Les nouvelles armes ont maintenant **exactement les mêmes** mouvements que les autres. |
| 4+7 | ReplicatedStorage ▸ WeaponSystem ▸ **GunAnimator** | A1–A7 : en 1ʳᵉ personne, ces mouvements sont ajoutés aux bras. Ils **s'effacent en visée** (en douceur), donc le viseur reste aligné et le tir reste précis. En 3ᵉ personne, ils sont ajoutés aux épaules. Le bras gauche est tourné de 180° (réglable). | Points 4 et 7 |
| 7 | ReplicatedStorage ▸ WeaponSystem ▸ **GunAnimConfig** | G1 : réglages `LeftArmTwistFP` et `LeftArmTwistTP` (180 par défaut). | Réglage de la rotation du bras gauche (1ʳᵉ et 3ᵉ personne). |
| 7 | ServerStorage ▸ NewGuns ▸ Mk47 mutant / Honeybadger / Barrett M82A1 ▸ **GunWeld** | N1–N3 : rotation du bras gauche côté **serveur**, remise à zéro quand on range l'arme. | Comme c'est côté serveur, **tout le monde** voit le bras correctement. |
| 5 | **WeaponController** | W1–W2 : chaque panneau de contrôles est lié à son arme. Il est supprimé si l'arme est détruite, et un nouveau panneau supprime les anciens. | Avant, quand une arme disparaissait sans être rangée, son panneau **restait** et les panneaux s'empilaient. |
| 5 | **ArenaViewKeeper** | J1 : surveille l'arme de chaque panneau (un seul événement, aucune boucle). | Filet de sécurité pour le point 5. |
| 8 | StarterPlayerScripts ▸ **ChatTips** | C1 : nouveau tip « Come back every day… ». C2 : le tip du join est **tiré au hasard**, et les autres suivent dans un ordre mélangé. | Point 8 |

**Nouveau :** LocalScript **DeagleGroupPrompt** (StarterPlayerScripts). Il ajoute un prompt « Join the group » (touche E) sur le Deagle exposé (`DeagleShow`) des maps PvP. Ce prompt ouvre la fenêtre officielle Roblox pour rejoindre le groupe.
- Si le joueur est déjà dans le groupe, il n'y a pas de prompt et le script s'arrête.
- Une fois que le joueur a rejoint, le prompt disparaît.
- Le script surveille **seulement** `Workspace ▸ CurrentMap`, donc il ne coûte rien pendant les combats.

## Optimisation

- **Aucune boucle permanente ajoutée** :
  - la boucle « perso visible » n'existe qu'en vue lock sans arme ;
  - les panneaux sont gérés par événements ;
  - le prompt du groupe n'écoute que le dossier de la map.
- Mouvements des armes :
  - ce sont quelques calculs par image, seulement quand une nouvelle arme est en main ;
  - les propriétés ne sont écrites que si elles changent ;
  - en 1ʳᵉ personne, les épaules ne sont plus touchées.
- Serveur :
  - le tri des redeems porte sur 30 éléments maximum et ne se fait qu'à chaque redeem ;
  - les armes de streak sont vérifiées 2 fois seulement, au chargement du joueur.
- Rien ne donne ni n'enlève de points.
- Les armes redonnées sont celles que l'arène donne déjà, donc aucun exploit possible.

## Réglages

- `GunAnimConfig.LeftArmTwistFP` / `LeftArmTwistTP` : mets `0` si, dans une des deux vues, le bras était déjà bon.
- En haut de **DeagleGroupPrompt** : `ACTION` / `OBJECT` (textes du prompt), `GROUP_ID`.
- **ChatTips** : la liste `TIPS`.

## Tests

1. **Arène sans arme** : passe en 1ʳᵉ personne, puis en lock (B). Le perso reste visible et ne clignote plus.
2. **UGC redeems** : fais 2 redeems sur 2 serveurs. Le plus récent est en haut et l'ordre ne bouge plus.
3. **Changement de serveur PvP** : avec une streak qui donne des armes, rejoins directement un autre serveur en PvP. Les armes de streak arrivent en 1 à 4 s.
4. **Nouvelles armes** :
   - saute et atterris : les bras descendent puis remontent ;
   - strafe gauche/droite et slide : l'arme penche ;
   - vise en strafant : l'effet s'efface et le tir reste précis ;
   - vérifie en 1ʳᵉ et en 3ᵉ personne.
5. **Bras gauche** : il est dans le bon sens, en 1ʳᵉ et en 3ᵉ personne, et vu par un autre joueur.
6. **Panneaux** : change d'armes plusieurs fois et meurs avec une arme en main. Il n'y a jamais 2 panneaux de contrôles.
7. **Deagle** (map PvP, compte pas dans le groupe) : approche-toi et appuie sur E. La fenêtre « rejoindre le groupe » s'ouvre.
8. **Tips** : rejoins 3 fois. Le 1ᵉʳ tip n'est pas toujours le même.
