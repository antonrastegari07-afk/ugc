# 🎄 Noel178 — TOUT Noël en une fois (remplace Noel176 et Noel177)

Bundle : `INSTALLERS_v178` · Id : `Noel178`

Même installeur que `Noel176` (UI du pass + pièce 3D, Shockwave Hammer, vrais rennes de la quête de Santa), avec tout le marteau de la v177 et ces corrections :

## Nouveau dans v178
| Demande | Ce qui change |
|---|---|
| IDs déjà connus à remplir à la main | `HAMMER_CONFIG` arrive **déjà rempli** : 15 textures (celles de la faux + celles de `Workspace ▸ DonationEffect`) et les sons : **tes sons de la v177 sont gardés** (Equip, Land, Swing, Kick, Slam, Whoosh), les autres sont pris dans ton jeu (`WeaponSounds`, `SoundService ▸ ImpactSound`, le son « prêt » de la faux) |
| La sortie du marteau finit sur l'ancienne pose de repos | `Hammer_Equip` : la sortie et le coup au sol restent, puis le perso rejoint **exactement** la nouvelle pose de repos |
| Repos : pieds collés vers l'intérieur | `Hammer_Idle` : jambes droites, légèrement écartées vers l'extérieur, pointes de pieds un peu ouvertes |
| Impact du rebond = juste des ondes | refait à la main : le sol se soulève (cailloux de la **même matière et couleur que le sol**, penchés vers l'extérieur, qui ressortent puis s'enfoncent), mottes projetées qui retombent, croissants de souffle tout autour en 2 vagues, onde texturée au sol, couronne de poussière / neige, étincelles en traits, colonne de vent sous les pieds, rayons brefs |
| Effet de rechargement trop simple | des filets d'énergie sont aspirés dans la masse, puis étoile à 4 branches qui tourne, petits rayons, scintillement, et la masse s'illumine un instant |
| Optimisé | cailloux et mottes coupés quand la qualité baisse (FPS bas, particules coupées, graphismes bas), moins de cailloux pour les autres joueurs, une seule boucle de 1 s pour les mottes |

Encore à faire de ton côté : **les 5 animations** (Save to Roblox). Facultatif : l'icône du marteau (`Icon`) et 3 sons sans équivalent dans ton jeu (`Footstep`, `DragLoop`, `Catch`).

## Déjà dans v177 (que tu n'as pas encore installée)
| Demande | Ce qui change |
|---|---|
| Rebond impossible en l'air | `AirBounce = true` : 1 rebond en l'air avant de retoucher le sol (salto plus rapide, petite remontée `AirHop`, onde de choc en plein vol) |
| Bras gauche qui lève le manche en marchant | `Hammer_Run` : bras et marteau fixes (même prise qu'au repos), seules les jambes et le corps bougent |
| Animation de repos bizarre | `Hammer_Idle` refaite : debout, même prise que la course, petite respiration |
| Corriger sa direction en l'air | pendant le vol : le rebond tourne vers où tu vas (`AirSteer = 110` °/s), tirer en arrière freine |
| Le rebond part un peu à gauche / à droite | direction reprise à l'impact, collée pile devant la caméra si tu vises à moins de 14° (`AimSnap`), rien sous 10° (`AirSteerDeadZone`), secousse caméra sans rotation gauche/droite |
| Pas assez de poussée horizontale | `Forward` : Petit 50, Moyen 74, Grand 88 ; l'élan grandit pendant la montée (vitesse totale toujours sous `MaxSpeed = 112`) |
| Traînées trop discrètes | plus longues (`TrailLifetime = 0.5`) et plus larges (`TrailWidth = 1.35`) |
| Pendentif du mauvais bord | anneau tourné d'un demi-tour autour du manche : il pend sous le manche, même pendule que la faux |
| Lignes de vitesse | fines traînées aux mains et aux pieds + traits autour du corps pendant le salto et le vol (sobres) |
| Étincelles en marchant | de temps en temps, là où la masse touche le sol (petite gerbe + éclat + poussière) |
| Effet « rechargé » | petite aura tant que le rebond est prêt (normal et doré) |
| Doré plus scintillant | éclats au hasard plus nombreux (`GoldSparkle = 1.6`) + traînée d'étincelles dorées quand il bouge |
| Performances | baisse automatique des effets si les images par seconde tombent (`LowEnd.MinFPS = 40`, `VeryLowFPS = 25`), si les particules sont coupées / graphismes bas dans les Settings, et sur mobile |
| Aperçu dans le pass | carte du marteau : « ▶ VIEW » qui apparaît en fondu + flèche « HAMMER » ; un clic ouvre une page où **ton perso** fait le rebond en boucle avec les effets, marteau normal puis doré |

## Installation (depuis ton jeu actuel, où Noel177 est installé)
(Si c'est encore Noel176 qui est installé : désinstalle `INSTALLERS_v176.Noel176` à la place de Noel177 à l'étape 2.)
1. Mets `INSTALLERS_v178.rbxmx` dans `ServerStorage` (glisser le fichier dans Studio).
2. Barre de commande, Studio arrêté. D'abord **désinstaller Noel177** :
   ```lua
   require(game.ServerStorage.INSTALLERS_v177.Noel177)("uninstall")
   ```
   (les imports du marteau et du renne retournent dans Workspace, prêts pour v178)
3. Vérifier puis installer :
   ```lua
   require(game.ServerStorage.INSTALLERS_v178.Noel178)("check")
   require(game.ServerStorage.INSTALLERS_v178.Noel178)()
   ```
4. Si `check` dit qu'un import manque : **Avatar ▸ Import 3D** dans Workspace (`ShockwaveHammer.glb` et/ou `Reindeer.glb`,
   dans `assets/Noel176/`), puis relance le `check`.
5. Animations : `ReplicatedStorage ▸ NpcAnimations ▸ ShockwaveHammer` → clic droit ▸ **Save to Roblox** sur chaque `Hammer_…`,
   colle les 5 IDs dans `HAMMER_CONFIG ▸ Animations`. `Hammer_Idle`, `Hammer_Run` et `Hammer_Equip` ont changé : republie-les.
   (Textures et sons : rien à faire, ils sont déjà remplis.)
6. Publie le jeu.

Désinstaller : `require(game.ServerStorage.INSTALLERS_v178.Noel178)("uninstall")`

## Ce qui est créé / modifié
| Où | Quoi |
|---|---|
| `StarterPlayerScripts ▸ ChristmasEvent_Client` | 18 retouches : UI du pass (10 de v176) + carte du marteau cliquable, flèche, page d'aperçu |
| `ServerScriptService ▸ ChristmasEvent_Server` | `giveTool` : le marteau est donné par `ShockwaveHammer_Server` |
| `ServerScriptService ▸ SantaQuest ▸ SantaQuest_Client` | 6 retouches : vrais rennes, anim de repos, contour noir, effets d'approche, nouvelle collecte |
| `ReplicatedStorage ▸ HAMMER_CONFIG` / `HammerFX` | réglages et effets du marteau |
| `ReplicatedStorage ▸ ShockwaveHammerPreview` | les 2 marteaux montrés dans la page d'aperçu (sans scripts) |
| `ServerScriptService ▸ ShockwaveHammer_Server` | numéros de série, livraison, rebond vérifié |
| `StarterPlayerScripts ▸ ShockwaveHammer_Client` | animations, rebond (sol + air), contrôle en vol, boutons |
| `ReplicatedStorage ▸ ReindeerIdleAnim` | anim de repos du renne |
| `ReplicatedStorage ▸ NpcAnimations ▸ ShockwaveHammer` | `Hammer_Idle / Run / Air / Equip / Bounce` |

Repère dans les scripts modifiés : `[Noel178]`. La désinstallation remet tout comme avant et renvoie les imports dans Workspace.
Si `Noel176`, `Noel177` (ou les anciens `ChristmasUI173`, `ShockwaveHammer174`, `SantaReindeer175`) est encore installé,
`Noel178` refuse sans rien toucher et affiche la commande `("uninstall")` à lancer avant.

## Réglages utiles (`HAMMER_CONFIG`)
- `Bounce` : `AirBounce`, `AirHop`, `AirSteer`, `AirSteerDeadZone`, `AimSnap`, `ForwardTime`, `MaxSpeed`, `FovKick`, `Shake`.
- `Effects` : `TrailLifetime`, `TrailWidth`, `SpeedLines`, `WalkSparks`, `ReadyFlash`, `GoldTrail`, `GoldSparkle`.
- `LowEnd` : `ParticleScale` (mobile), `MinFPS`, `VeryLowFPS`.

## Crédit
Renne : « Day 6 - Reindeer » par Lilly! (Sketchfab), licence CC-BY 4.0 : le crédit est à garder (par ex. dans la description du jeu).

## Les cachettes des rennes (aux endroits des pages d'Halloween)
L'installeur pose `Workspace ▸ SantaQuest_ReindeerSpots ▸ Reindeer1…6` aux mêmes endroits que
`Workspace ▸ JackQuest_PageSpots ▸ Page1…6`. L'ancienne place est gardée dans l'attribut `Noel178_AvantCFrame` et remise par `("uninstall")`.
