# 🎄 Noel176 — TOUT Noël en une fois

Bundle : `INSTALLERS_v176` · Id : `Noel176`

Un seul installeur qui fait tout ce que faisaient `ChristmasUI173`, `ChristmasCoin173`, `ShockwaveHammer174` et `SantaReindeer175`,
avec le **rebond du marteau refait** (pirouette → salto arrière → pieds sur la masse à la fin → rebond violent sans délai).

## 1) Avant d'installer : les 3 modèles à importer
Les 3 fichiers sont dans `assets/Noel176/`. Dans Studio : **Avatar ▸ Import 3D**, un par un, dans **Workspace**, sans rien renommer à l'intérieur.

| Fichier | Ce que l'installeur en fait |
|---|---|
| `ChristmasCoin.fbx` | la pièce de Noël 3D → `ReplicatedStorage ▸ ChristmasEventAssets ▸ ChristmasCoin` |
| `ShockwaveHammer.glb` | les 2 marteaux (normal + doré) → `ServerStorage ▸ ShockwaveHammer` (l'import est rangé dans `_Import`) |
| `Reindeer.glb` | le renne de la quête → `ServerScriptService ▸ SantaQuest ▸ Assets ▸ Reindeer` (l'import est rangé dans `ServerStorage ▸ Noel176_Import`) |

Il faut que la quête de Santa (`SantaQuest172`) soit déjà installée.
Un import oublié = un avertissement dans la sortie, le reste s'installe quand même (refais l'import puis relance l'installeur).

## 2) Commandes (barre de commande, Studio arrêté)
Vérifier :
```lua
require(game.ServerStorage.INSTALLERS_v176.Noel176)("check")
```
Installer :
```lua
require(game.ServerStorage.INSTALLERS_v176.Noel176)()
```
Désinstaller :
```lua
require(game.ServerStorage.INSTALLERS_v176.Noel176)("uninstall")
```
Ensuite : **publie le jeu**.

Si les anciens installeurs séparés (`ChristmasUI173`, `ShockwaveHammer174`, `SantaReindeer175`) sont encore installés,
`Noel176` refuse sans rien toucher et affiche les commandes `("uninstall")` à lancer avant.

## 3) Ce qui est créé / modifié
| Où | Quoi |
|---|---|
| `StarterPlayerScripts ▸ ChristmasEvent_Client` | 10 retouches de l'UI du pass (boutons couleurs Halloween, cadre des points en fondu, pièce 3D) |
| `ServerScriptService ▸ ChristmasEvent_Server` | `giveTool` : le marteau est donné par `ShockwaveHammer_Server` |
| `ServerScriptService ▸ SantaQuest ▸ SantaQuest_Client` | 6 retouches : vrais rennes, anim de repos, contour noir, effets d'approche, nouvelle collecte |
| `ReplicatedStorage ▸ HAMMER_CONFIG` / `HammerFX` | réglages et effets du marteau |
| `ServerScriptService ▸ ShockwaveHammer_Server` | numéros de série, livraison, rebond vérifié |
| `StarterPlayerScripts ▸ ShockwaveHammer_Client` | animations, rebond, boutons |
| `ReplicatedStorage ▸ ReindeerIdleAnim` | anim de repos du renne |
| `ReplicatedStorage ▸ NpcAnimations ▸ ShockwaveHammer` | `Hammer_Idle / Run / Air / Equip / Bounce` |

Repère dans les scripts modifiés : `[Noel176]`. La désinstallation remet tout comme avant et renvoie les imports dans Workspace.

## 4) Le nouveau rebond (animation `Hammer_Bounce`, 1,2 s)
| Temps | Ce qui se passe |
|---|---|
| 0 → 0,20 s | **pirouette** vers la gauche : elle se tourne de profil, genou droit levé, le marteau part en arrière et balaie autour d'elle |
| 0,20 s | **le saut part** (`HopAt`) |
| 0,22 → 0,30 s | **jambe droite lancée en l'air**, tout de suite → le salto arrière démarre (pas de pieds sur la masse avant) |
| 0,30 → 0,65 s | **salto arrière** groupé en tenant le manche, elle sort du salto **face à la caméra** |
| 0,80 s | **pieds SUR la masse** (repère `Slam`) : onde de choc + propulsion **dans la même image** |
| 0,80 → 0,95 s | rebond violent : jambes tendues d'un coup, elle part en arrière montée sur le marteau |
| 0,95 → 1,2 s | elle finit la pirouette (se retourne vers l'avant), le marteau revient sur le côté droit |

**Aucun délai à l'atterrissage** : si elle touche le sol avant 0,8 s, l'animation saute direct à l'impact et la propulsion part tout de suite ;
si elle est encore en l'air à 0,8 s, l'animation attend pieds sur la masse et l'impact part au moment où elle touche le sol.
Coup de FOV plus sec et plus fort (`FovKick = 10`), secousse plus forte (`Shake = 0.6`).

Réglages dans `HAMMER_CONFIG ▸ Bounce` : `HopAt = 0.20`, `HopHeight = 7.5`, `SlamDelay = 0.80`, `AntiCheatGrace = 2.2`.
Sons du rebond dans l'ordre : `Swing` (pirouette), `Kick` (jambe lancée), `Flip` (salto arrière), `Slam` (pieds sur la masse), `Whoosh`, `Catch`.

Aperçus : `assets/Noel176/apercu_rebond_34.png` (vue 3/4) et `apercu_rebond_profil.png` (vue de profil).

## L'or des marteaux (brillant, avec reflets)
- `ShockwaveHammer.glb` a de nouvelles textures : or franc (plus de beige ni de crème), **métal à 100 %** et **très lisse** sur tout l'or
  (marteau doré en entier, bordures dorées du marteau normal) : le ciel et les lumières se reflètent dedans.
- **Éclats qui scintillent** sur la masse : beaucoup sur le doré, un peu sur le normal
  (`HAMMER_CONFIG ▸ Effects` : `GoldStars`, `NormalGlints`, `GoldGlintRate`, `NormalGlintRate`).
- Si la sortie de l'installeur dit « pas de carte métal », Studio n'a pas gardé les cartes du fichier : mets les images de
  `assets/Noel176/textures/` dans `Handle ▸ SurfaceAppearance` (`_Metal` → MetalnessMap, `_Rough` → RoughnessMap, `_Color` → ColorMap).
- Aperçu des textures : `assets/Noel176/apercu_or_textures.png` (doré à gauche, normal à droite).

## Après l'installation
- **Animations du marteau** : `ReplicatedStorage ▸ NpcAnimations ▸ ShockwaveHammer` → clic droit sur chaque `Hammer_…` ▸ **Save to Roblox**,
  puis colle les 5 IDs dans `HAMMER_CONFIG ▸ Animations`. Sans IDs, elles marchent seulement dans Studio.
  Si tu avais déjà publié `Hammer_Bounce` en v174, **republie-le** : c'est une nouvelle animation.
- Le reste est comme dans les LISEZMOI de `ChristmasUI173`, `ChristmasCoin173`, `ShockwaveHammer174` et `SantaReindeer175`.

## Crédit
Renne : « Day 6 - Reindeer » par Lilly! (Sketchfab), licence CC-BY 4.0 : le crédit est à garder (par ex. dans la description du jeu).

## Les cachettes des rennes (aux endroits des pages d'Halloween)
L'installeur pose `Workspace ▸ SantaQuest_ReindeerSpots ▸ Reindeer1…6` aux mêmes endroits que
`Workspace ▸ JackQuest_PageSpots ▸ Page1…6` (même X/Z, posé sur le sol sous la page, tourné comme la page).
L'ancienne place est gardée dans l'attribut `Noel176_AvantCFrame` et remise par `("uninstall")`.
