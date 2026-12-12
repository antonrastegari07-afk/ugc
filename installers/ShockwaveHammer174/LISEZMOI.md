# ShockwaveHammer174 — le Shockwave Hammer (palier t10 du pass de Noël)

Bundle : `INSTALLERS_v174` · Id : `ShockwaveHammer174`

## Ce que ça ajoute
- **Le marteau du palier t10** (6300 coins) : numéroté (`Shockwave Hammer #12`), les **150 premiers sont dorés**.
  Les devs reçoivent un marteau doré « DEV » (aucun numéro réservé).
- **Le médaillon numéroté de la faux** accroché au pommeau (même physique, il bouge en garde).
- **Le rebond** (clic / tap / gâchette, ou Q / bouton X / bouton « BOUNCE » sur mobile) :
  comme la référence : le marteau part devant → **salto avant** en tenant le marteau → on retombe **les pieds sur la masse**,
  marteau entre les jambes (comme un pogo) → la masse (onde de choc) explose et **propulse** vers le haut et vers l'avant
  (dans la direction où tu marches) → le marteau quitte tes pieds et revient sur le côté droit.
  - 1 rebond, recharge **3 s**, pas de rebond en l'air (`AirBounce = false`).
  - Force `Petit` / `Moyen` / `Grand` dans `HAMMER_CONFIG ▸ Power`.
  - **Aucun effet sur les autres joueurs** (ni dégât, ni poussée) : seulement les effets visuels.
- **Effet au sol** : grosse onde rouge + or + vert avec un peu de neige (normal), étoiles dorées (doré).
- **Petites traînées** sur la masse pendant les coups.
- **5 animations R6** : garde (Idle), course (Run), en l'air (Air), sortie (Equip), rebond (Bounce).

## Avant d'installer (1 fois)
1. Dans Studio : **Avatar ▸ Import 3D** → `assets/ShockwaveHammer/ShockwaveHammer.glb` → l'importer dans **Workspace**
   (il contient `Hammer_Normal`, `Hammer_Gold` et le repère `Hammer_Marker`, textures incluses).
2. Ne pas le renommer à l'intérieur. L'installeur le trouve tout seul et le range dans
   `ServerStorage ▸ ShockwaveHammer ▸ _Import`.

## Commandes (barre de commande, Studio arrêté)
Vérifier :
```lua
require(game.ServerStorage.INSTALLERS_v174.ShockwaveHammer174)("check")
```
Installer :
```lua
require(game.ServerStorage.INSTALLERS_v174.ShockwaveHammer174)()
```
Désinstaller :
```lua
require(game.ServerStorage.INSTALLERS_v174.ShockwaveHammer174)("uninstall")
```

## Ce qui est créé / modifié
| Où | Quoi |
|---|---|
| `ServerScriptService ▸ ChristmasEvent_Server` | `giveTool` : « ShockwaveHammer » est donné par `ShockwaveHammer_Server` (numéro, doré) |
| `ReplicatedStorage ▸ HAMMER_CONFIG` | tous les réglages |
| `ReplicatedStorage ▸ HammerFX` | effets (onde, traînées, étoiles, médaillon) |
| `ServerScriptService ▸ ShockwaveHammer_Server` | numéros de série (DataStore `ShockwaveHammer_v1`), livraison, rebond vérifié |
| `StarterPlayerScripts ▸ ShockwaveHammer_Client` | animations, rebond, boutons |
| `ServerStorage ▸ ShockwaveHammer` | `Hammer_Normal`, `Hammer_Gold`, `_Import` |
| `ServerStorage ▸ ChristmasEventTools ▸ ShockwaveHammer` | modèle : rend le palier t10 achetable |
| `ReplicatedStorage ▸ NpcAnimations ▸ ShockwaveHammer` | `Hammer_Idle / Run / Air / Equip / Bounce` |

La désinstallation retire tout et remet l'import dans Workspace. Les numéros déjà donnés restent dans le DataStore.

## Après l'installation
- **Animations** : `ReplicatedStorage ▸ NpcAnimations ▸ ShockwaveHammer` → clic droit sur chaque `Hammer_…` ▸ **Save to Roblox**,
  puis colle les 5 IDs dans `HAMMER_CONFIG ▸ Animations`. Sans IDs, elles marchent seulement dans Studio.
- **Sons** : `HAMMER_CONFIG ▸ Sounds`, une case par mouvement qui fait du bruit. Colle l'ID de ton son dans `Id` :
  - sortie : `Equip` (début), `EquipSwing` (passe par-dessus l'épaule), `EquipThud` (la masse se pose au sol) ;
  - course : `Footstep` (chaque pas), `DragLoop` (la masse qui racle le sol, en boucle tant que tu cours) ;
  - atterrissage : `Land` ;
  - rebond, dans l'ordre : `Swing` (le marteau part devant), `Flip` (salto), `Slam` (pieds sur la masse : onde de choc),
    `Kick` (propulsion), `Whoosh` (le marteau revient sur le côté), `Catch` (les mains se resserrent à la fin) ;
  - `Ready` (rebond rechargé).
  Id vide = son intégré de Roblox pour `Equip`, `Swing`, `Slam`, `Ready` ; silence pour les autres.
  Les sons des animations partent pile au bon moment grâce aux repères posés dans les animations (`MarkerSounds`).
- **Anti-cheat de vitesse** : pendant un rebond, l'attribut joueur `HammerBounceUntil` (heure de fin) est posé,
  et `_G.ShockwaveHammerIsBouncing(player)` renvoie `true`. Ton anti-cheat doit ignorer la vitesse pendant ce temps.
- **Tester dans Studio** (Play, barre de commande serveur) :
  `_G.HammerGive("TonPseudo")` donne un marteau, `_G.HammerReset("TonPseudo")` le retire (Studio seulement).

## Sécurité
- Le serveur décide qui a le marteau (palier t10 vérifié par le pass) et réserve le numéro d'un seul coup (pas de doublon).
- Le client demande seulement un rebond : le serveur vérifie recharge, marteau en main, joueur vivant.
- Aucun point gagné ou perdu. Aucune boucle permanente : tout passe par des événements.
