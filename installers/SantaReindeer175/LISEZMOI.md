# 🦌 SantaReindeer175 — les vrais rennes de la quête de Santa (v175)

Tes rennes (`assets/SantaReindeer/reindeer.glb`) remplacent les rennes dessinés de la quête « 6 rennes perdus ».

## Ce qui change
| | |
|---|---|
| 🎬 **Anim de repos** | celle de ton fichier (1,7 s en boucle), jouée par le jeu en bougeant les os : **rien à uploader** |
| 🦶 **Au sol** | le renne est mis à la bonne taille (`DeerHeight = 7` studs, bois compris), centré sur sa cachette, **sabots posés sur le sol** (le jeu cherche le sol sous la Part, même si elle est un peu enfoncée) |
| 🧭 **Sens** | il regarde du côté avant de la Part de la cachette (face avant = -Z) ; `DeerYaw` pour tourner à la main |
| ⚫ **Contour noir** | toujours visible (coupé au-delà de 260 studs pour la perf) |
| ✨ **Quand tu t'approches** (comme les pages) | lueur chaude qui « respire » sur le renne, plus d'étoiles, petite lumière plus forte, petit éclat d'étoiles |
| 🛷 **Collecte (nouvelle)** | il fait **2 bonds de joie** en se tournant vers Santa (cloche), puis **bouffée de neige + grelots** et il **s'envole au galop dans le ciel** vers Santa avec une traînée d'étoiles dorées. Plus d'effet « page » sur ton perso. |

## Installation
1. Dans Studio : **Import 3D** du fichier `reindeer.glb` → il arrive dans **Workspace** (garde les os / le squelette, ne change rien).
2. Lance dans la barre de commande :
   - vérifier : `require(game.ServerStorage.INSTALLERS_v175.SantaReindeer175)("check")`
   - installer : `require(game.ServerStorage.INSTALLERS_v175.SantaReindeer175)()`
   - désinstaller : `require(game.ServerStorage.INSTALLERS_v175.SantaReindeer175)("uninstall")`
3. L'installeur :
   - fait **ServerScriptService ▸ SantaQuest ▸ Assets ▸ Reindeer** (copie propre : pas de script, pas de Humanoid, rien de solide) ;
   - range l'import dans **ServerStorage ▸ SantaReindeer175_Import** (il quitte la map) ;
   - met de côté un ancien `Assets ▸ Reindeer` dans **ServerStorage ▸ Reindeer_avant175** ;
   - crée **ReplicatedStorage ▸ ReindeerIdleAnim** (l'anim de repos) ;
   - modifie **SantaQuest ▸ SantaQuest_Client** (6 endroits marqués `[SantaReindeer175]`).
4. La désinstallation remet tout comme avant (l'import retourne dans Workspace). Ctrl+Z marche aussi.

## Réglages (en haut de SantaQuest_Client, table `UI`)
- `DeerHeight = 7` : taille du renne (0 = taille de l'import)
- `DeerYaw = 0` : degrés en plus si ton renne regarde du mauvais côté
- `SnapToGround = true` : pattes sur le sol sous la cachette
- `AnimRadius = 140` : l'anim ne tourne qu'à moins de 140 studs
- `OutlineDistance = 22` : distance des effets d'approche
- `OutlineColor` (noir) / `NearGlow` (lueur)

## Sécurité / perf
- Rien ne change côté serveur : c'est toujours lui qui vérifie la distance et compte les rennes.
- Pas de nouvelle boucle : l'animation passe par la boucle des rennes qui existait déjà (elle s'arrête toute seule quand il n'y a plus de renne).
- Renne immobile = il n'est plus redéplacé à chaque image ; anim seulement près de toi.
- Si l'os du fichier n'est pas retrouvé (import différent), le renne reste visible et immobile, avec un message `[SantaQuest]` dans la sortie.
