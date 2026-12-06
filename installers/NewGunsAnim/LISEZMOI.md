# 🔫 NewGunsAnim (paquet v114) — 3 armes ANIMÉES

Honey Badger · Barrett M82A1 · Mk47 Mutant, avec de **vraies animations** (bras + arme + chargeur + culasse),
en **1re personne** (viewmodel) et en **3e personne** (vu par les autres joueurs).

> ⚠️ **La v114 remplace la v113** (elle touche les mêmes scripts et le même dossier `ServerStorage ▸ NewGuns`).
> L'installeur refuse de s'installer tant que la v113 est là. Le Regen Coil et la streak reviendront plus tard.

## 1. Installation (jeu ARRÊTÉ, Barre de commande, une ligne à la fois)
1. Désinstalle la v113 (si elle est installée) :
   ```lua
   require(game.ServerStorage.INSTALLERS_v113.NewGuns)("uninstall")
   ```
2. Insère les animations : clic droit sur `ServerStorage` ▸ **Insert from File…** ▸ `livrables/GUNANIMS_v114.rbxm`
   (un dossier `GUNANIMS_v114` apparaît ; s'il arrive dans Workspace, ce n'est pas grave).
3. Insère `INSTALLERS_v114.rbxmx` dans `ServerStorage`, puis :
   ```lua
   require(game.ServerStorage.INSTALLERS_v114.NewGunsAnim)("check")      -- vérifie sans rien changer
   require(game.ServerStorage.INSTALLERS_v114.NewGunsAnim)()               -- installe
   require(game.ServerStorage.INSTALLERS_v114.NewGunsAnim)("uninstall")  -- retire tout
   ```
- Relancer l'installation ne crée **aucun doublon** (« déjà installé »).
- **Un seul point d'annulation** (Ctrl+Z annule tout). Lignes `[OK]` / `[ERREUR]` par arme + un RÉSUMÉ ; une erreur sur une arme n'arrête pas les autres.
- Copies d'origine des scripts modifiés : `ServerStorage ▸ BACKUP_NewGunsAnim_v1`.

## 2. Ce qui est CRÉÉ
| Chemin (Explorer) | Quoi |
|---|---|
| `ServerStorage ▸ NewGuns ▸ Honeybadger / Mk47 mutant / Barrett M82A1` | Les 3 armes. `Handle` (= la main, invisible), `Flash` (bout du canon), `Part` (le modèle : `Body` + pièces mobiles `Mag`, `Bolt`), `Receiver`, `WeaponHud`, `Recoil`, contour noir (`Highlight`, copié de ton AK47), scripts `Stats`, `GunClient`, `GunServer`, `GunWeld` |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnimator` | Joue les animations, les sons calés sur les repères, le chargeur qui tombe, la culasse, le point rouge, la secousse du Barrett. **Que de l'image et du son** : aucune logique de jeu |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnimConfig` | **Le seul fichier à régler** : Ids d'animation publiés, sons, secousse |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunTypes` | Le « cerveau » par type (tir, visée par viseur, sons de tir) — même module qu'en v113 |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnims` | Les 87 KeyframeSequences (c'est le dossier `GUNANIMS_v114` déplacé et renommé) |
| `StarterPlayer ▸ StarterPlayerScripts ▸ GunAnimObserver` | Sons + chargeur des armes animées des **autres** joueurs (aucun réseau) |

## 3. Ce qui est MODIFIÉ (et pourquoi)
| Script | Changement |
|---|---|
| `WeaponSystem ▸ WeaponController` | 8 petits branchements (`if Extra.GA then … end`, tous protégés par `pcall`) : à l'équipement, au tir, au rechargement, à l'inspection, au clic à vide, au rangement, et quand le viewmodel est construit. **Pour toutes tes autres armes `Extra.GA` est vide → rien ne change.** + rafale et rechargement annoncé au serveur (comme v113) |
| `WeaponSystem ▸ WeaponServer` | Munitions vérifiées par le serveur pour les nouvelles armes (comme v113) |
| `ReplicatedStorage ▸ AnimLive` | Si rien n'est publié dans l'Anim Studio pour une nouvelle arme, la visée **et la fenêtre d'éjection** calculées à la fabrication sont gardées (avant : effacées) |
| `ServerScriptService ▸ tp1v1 new gestion` | L'arène trouve aussi les armes dans `ServerStorage ▸ NewGuns` |

## 3 bis. 🗑️ Supprimer le gros modèle « new guns and regen coil. » (après l'installation)
L'installeur garde une **copie des 3 modèles** utiles dans `ServerStorage ▸ NewGunsAnim_Sources` (jamais retirée, même à la désinstallation) : les armes fabriquées n'ont plus besoin de Workspace.
Quand les 3 armes marchent :
1. Si tu veux garder le **Regen Coil** pour plus tard : glisse sa pièce `Workspace ▸ new guns and regen coil. ▸ Handle` (celle avec le son `CoilSound`) dans `ServerStorage` **avant**.
2. Supprime `Workspace ▸ new guns and regen coil.` (les 126 autres armes partent avec).
3. Réinstaller plus tard reste possible : l'installeur prend alors la copie de `NewGunsAnim_Sources`.

**À retirer aussi** : les 129 armes de la v113 que tu avais mises dans `StarterPack` pour les tests (dont un ancien « Honeybadger », « Mk47 mutant » et « Barrett M82A1 » **sans animation**, qui se mélangeraient aux nouveaux). Elles ne servent plus.

## 4. Ce qui est SUPPRIMÉ
**Rien.** Les modèles de `Workspace ▸ new guns and regen coil.` ne sont pas touchés (ils peuvent être directement dedans ou dans son sous-dossier `Model`).
À la désinstallation, le dossier d'animations retourne dans `ServerStorage ▸ GUNANIMS_v114` (pas effacé).

## 5. Comment ça marche (et pourquoi pas de lag / pas d'exploit)
- **1re personne** : le WeaponController construit son viewmodel comme d'habitude ; `GunAnimator` remplace juste ses 3 soudures (bras droit, bras gauche, arme) par des Motor6D animés. En visée, le repère d'œil est posé au **centre exact** de l'écran (même calcul que ton contrôleur).
- **3e personne** : le serveur tient l'arme par un Motor6D `GunHandle` (au lieu de `RightGrip`) et les épaules R6 restent normales → les animations jouées par le client sont **vues par tout le monde** (réplication normale de Roblox, zéro RemoteEvent ajouté).
- **Logique inchangée** : dégâts, munitions, cadence, durée de rechargement restent au WeaponController + serveur. Les animations ne peuvent **ni donner ni retirer de points**, ni tirer plus vite.
- **Coût** : un seul `RenderStep` par arme tenue (quelques calculs de CFrame). Rien ne tourne quand l'arme est rangée.
- **Sécurité** : si les animations manquent (Ids pas publiés dans le vrai jeu), l'arme reprend l'**ancienne prise** (WeaponWeld) au lieu de casser.

## 6. ⭐ Publier les animations (obligatoire pour le VRAI jeu)
Dans **Studio, tout marche sans rien publier** (les KeyframeSequences de `GunAnims` sont utilisées directement).
Pour les serveurs publiés, Roblox exige des animations publiées :
1. `ReplicatedStorage ▸ WeaponSystem ▸ GunAnims ▸ <arme>` : clic droit sur chaque KeyframeSequence ▸ **Save to Roblox…** (publie-la sous **ton compte ou ton groupe — le même propriétaire que le jeu**, sinon elle ne se lit pas).
2. Copie le numéro obtenu dans `GunAnimConfig`, à la ligne du même nom (ex. `FP_ReloadTac = "rbxassetid://123456"` ou juste `"123456"`).
3. Une arme s'active dès que ses `FP_Idle` **et** `TP_Idle` sont remplis ; une animation sans Id ne joue simplement pas.
4. Quand tout est collé, tu peux déplacer `GunAnims` dans `ServerStorage` pour alléger le chargement (≈ 630 Ko) — sauf si tu veux encore tester dans Studio sans Id.

**Les 29 animations par arme** (87 au total) — FP = 1re personne, TP = 3e personne :
`Idle, Walk, Sprint, EquipFirst, Equip, Unequip, FireHip, FireADS, ADSIn, ADSOut, ReloadTac, ReloadEmpty, Inspect, DryFire` (FP **et** TP) + `AimIdle` (TP seulement).
Priorités : Idle/Walk/Sprint = Action · AimIdle = Action2 · tirs et visée = Action3 · rechargements, sorties, inspection, clic à vide = Action4.

## 7. 📋 Tableau par arme
| | Honey Badger | Barrett M82A1 | Mk47 Mutant |
|---|---|---|---|
| Style | rapide, viseur métallique | lourd, secousse caméra, lunette plein écran + sensibilité ×0,22 | chargeur AK « basculé », point rouge qui s'allume en visée |
| Sortie (1re fois / ensuite) | 1,25 s / 0,45 s | 1,80 s / 0,80 s | 1,40 s / 0,55 s |
| Rechargement tactique | 2,0 s | 3,2 s | 2,4 s |
| Rechargement à vide | 2,5 s (bouton de culasse) | 3,9 s (levier, bras gauche par-dessus l'arme) | 2,9 s (levier) |
| Inspection (V) | 3,2 s | 4,0 s | 3,4 s |
| Tir (hanche / visée) | 0,22 s | 0,62 s | 0,26 s |
| Repères rechargement tactique | MagOut 0,32 · MagDrop 0,57 · MagPouch/MagShow 0,90 · MagIn 1,28 · MagTap 1,37 | MagRelease 0,57 · MagOut 0,78 · MagDrop 1,10 · MagShow 1,50 · MagIn 2,27 · MagTap 2,37 | MagOut 0,42 · MagDrop 0,73 · MagShow 1,08 · MagIn 1,58 · MagTap 1,68 |
| Repères à vide (en plus) | BoltRelease 1,52 | ChargePull 2,85 · ChargeRelease 3,03 | ChargePull 1,75 · ChargeRelease 1,88 |
| Repères sortie 1re fois | ChargePull 0,47 · ChargeRelease 0,62 | ChargePull 0,83 · ChargeRelease 1,02 | ChargePull 0,47 · ChargeRelease 0,62 |
| Pièces animées | chargeur + culasse (reste ouverte après la dernière balle) | chargeur | chargeur |
| Stats (dans `Stats`) | 25 dégâts · 13 tirs/s · 30/510 | 110 dégâts · 1 tir / 0,6 s · 10/150 · portée 2000 | 29 dégâts · 10 tirs/s · 30/510 |

Tous les fichiers : 60 images/seconde, repères `KeyframeMarker` aux temps ci-dessus (table complète : `livrables/summary.json`).

### Sons (dans `GunAnimConfig ▸ Sons`, tous pris dans TA banque `ReplicatedStorage ▸ WeaponSounds`)
| Repère | Honey Badger | Barrett | Mk47 |
|---|---|---|---|
| MagOut | Mags/M4A1 Mag Out | Mags/AKM Mag Out (plus grave) | Mags/AKM Mag Out |
| MagDrop | Mags/BCM Mag Drop | Mags/Ammo Rounds Drop 2 | Mags/BCM Mag Drop |
| MagIn | Mags/New M4A1 Mag In | Mags/MAG pick up | Mags/AKM Mag In |
| ChargePull / Release | Bolts/MP5 Bolt Back / Release | Bolts/AKM Bolt Back / Kar98 bolt close | Bolts/ak74_bolt_back_new / AKM Bolt Back |
| BoltRelease | Bolts/MP5 Bolt Release | — | — |
| Clic à vide | Clicks/revolver hammer | idem | idem |
Chaque son : `Volume`, `Speed` (hauteur) et `Random` (petite variation à chaque fois) réglables.

## 8. Règles de réalisme suivies
- La main droite tient la poignée **sans jamais rentrer dans l'arme** ; la main gauche n'entre jamais dans l'arme (elle tient le chargeur **sur** le poing).
- Chargeurs insérés **en biais** (Mk47 : bascule AK, l'avant d'abord) ; aucune rotation impossible du poignet ou du coude ; les objets tenus s'enfoncent légèrement dans la main.
- Barrett : le bras gauche revient à gauche, le bras droit **baisse l'arme, la couche sur le côté et la ramène au centre**, et le bras gauche **passe par-dessus** l'arme pour tirer le levier — en restant **en bas à droite de l'écran** pour ne pas cacher la vue.
- Les bras R6 n'ont **pas de doigts** : la « prise » est faite par la position du poing.
- **Pièces fixes** (elles font partie du même mesh que le corps de l'arme, impossible de les séparer sans refaire le modèle) : levier d'armement des 3 armes, sélecteur, arrêtoir de culasse, culasse du Mk47 et du Barrett. Le geste de la main est animé, mais la pièce elle-même ne bouge pas. Seuls les vrais morceaux séparés bougent : chargeurs (3 armes) et culasse du Honey Badger.

## 9. ✅ Liste de tests en jeu
**A. Studio, Play Solo** (glisse les 3 armes de `ServerStorage ▸ NewGuns` dans `StarterPack`)
1. `("check")` puis `()` → « 3 arme(s) animée(s) fabriquée(s), 0 erreur(s) · animations OK ». Relance `()` → « déjà installé ».
2. 1re sortie de chaque arme : armement complet (levier) ; 2e sortie : sortie courte.
3. Hanche : idle qui respire, marche qui balance, sprint (arme baissée).
4. Visée (clic droit) : Honey Badger → œilleton centré sur la croix ; Mk47 → **point rouge qui apparaît** au centre ; Barrett → lunette plein écran, sensibilité très basse.
5. Tir : le **traçant part du bout du canon**, douilles éjectées à droite, Barrett → secousse caméra qui revient au centre.
6. Rechargement tactique (R avec balles restantes) : chargeur sorti, **lâché (il tombe puis disparaît)**, nouveau chargeur inséré en biais, tape ; sons calés.
7. Rechargement à vide : Honey Badger → culasse **ouverte** après la dernière balle, refermée par le bouton ; Mk47 / Barrett → levier tiré.
8. Inspection (V), puis tire pendant l'inspection → elle s'arrête proprement.
9. Vide aussi la réserve → clic à vide (son + petit geste), plus de tir possible.
10. Passe en 3e personne : mêmes gestes vus de l'extérieur, arme dans la main (pas dans le corps).
11. Range / ressors l'arme en plein rechargement, meurs en plein rechargement → rien ne reste bloqué (chargeur réaffiché).
12. Tes anciennes armes (AK47, Deagle, Sniper…) : **exactement comme avant**.

**B. Après avoir publié les Ids** (serveur local à 2 joueurs ou jeu publié)
13. Le 2e joueur voit les animations 3e personne du 1er, entend ses sons de rechargement et voit son chargeur tomber.
14. 1v1 : l'arme apparaît en arène.
15. Désinstalle `("uninstall")` → tout revient comme avant, `GUNANIMS_v114` retourne dans ServerStorage.

## 10. ⚠️ Points incertains
- **Test multijoueur dans Studio sans Id publié** : Roblox ne partage pas les animations « locales » entre clients → le 2e joueur ne voit les gestes qu'une fois les Ids publiés (normal).
- **Barrett en visée** : ta lunette plein écran cache le viewmodel (comme ton Sniper) — l'animation de tir en visée ne se voit donc qu'en 3e personne.
- **Anim Studio** : si tu republies des réglages de bras pour ces 3 armes dans l'Anim Studio, ils sont ignorés (les animations pilotent les bras).

## 11. 📦 Fichiers livrés (`installers/NewGunsAnim/livrables/`)
| Fichier | Quoi |
|---|---|
| `GUNANIMS_v114.rbxm` | Les 87 animations dans UN dossier (à insérer avant l'installation) |
| `animations/<Arme>_<FP/TP>_<Nom>.rbxm` | Les mêmes, une par fichier (si tu veux en republier une seule) |
| `blend/<Arme>_<FP/TP>.blend` | Fichiers Blender : toutes les animations à la suite sur la timeline, repères nommés, caméra 1re personne (70°) |
| `rendus/*.jpg` | Planches d'images (8 instants par animation, croix rouge = centre de l'écran) + vue EN VISÉE de chaque arme |
| `summary.json` | Durée, boucle, priorité et repères (temps + image) de chaque animation |
