# 🔫 NewGunsAnim v2 (paquet v115) — 3 armes ANIMÉES + Regen Coil + streak

Honey Badger · Barrett M82A1 · Mk47 Mutant, avec de **vraies animations** (bras + arme + chargeur + culasse),
en **1re personne** et en **3e personne**, + le **Regen Coil**, + les **récompenses permanentes de la streak**.

## 0. Ce qui change par rapport à la v114
| Demande | Ce qui a été fait |
|---|---|
| Bras gauche trop loin du perso (3e personne) | La main gauche tient maintenant le garde-main **par le côté gauche, juste devant le chargeur**, et le bras part **vers la poitrine** (avant : il flottait ~2 studs devant le corps). 1re personne : **inchangée** |
| Armes qui pointent vers le bas (3e personne) | La tenue au repos est **à l'horizontale** (avant : 7° vers le bas). Les gestes (rechargement, course…) gardent leur pose d'avant. 1re personne : **inchangée** |
| Recul vers le haut | La caméra ne monte presque plus (Honey Badger 0,15° · Mk47 0,22° · Barrett 0,9° par tir, avant : 0,5° / 0,5° / 5°). Le recul est maintenant surtout **horizontal : l'arme part vers l'ARRIÈRE** dans l'animation |
| Recul différent par arme | Honey Badger : coup sec et court, petit roulis à droite · Mk47 : coup plus fort, canon poussé à droite, retour **en deux temps** · Barrett : énorme poussée qui fait reculer l'épaule, retour lent et lourd |
| Armement à chaque sortie | L'animation de levier joue à **chaque** sortie de l'arme. On ne peut **pas tirer ni recharger** avant que le levier soit relâché (Honey Badger / Mk47 : 0,72 s · Barrett : 1,65 s) |
| Idle du bras gauche bizarre | Supprimé : la main gauche reste **immobile** sur le garde-main |
| Barrett | **3 balles** par chargeur · **300 dégâts** (tue d'un coup au corps) · rechargement **4,4 s** (avant 3,2) / à vide **5,5 s** (avant 3,9) · armement à la sortie **2,7 s** (avant 1,8) |
| Regen Coil | Fabriqué à partir de la pièce `Workspace ▸ new guns and regen coil. ▸ Handle` → `ServerStorage ▸ RegenCoil` (+3 PV/s tant qu'il est tenu, soin décidé par le serveur) |
| Streak | Les récompenses permanentes sont maintenant **les 3 armes + le Regen Coil** (voir §4) |

## 1. Installation (jeu ARRÊTÉ, Barre de commande, une ligne à la fois)
1. **Si la v114 est installée**, retire-la avec SON installeur (la v115 refuse de s'installer par-dessus) :
   ```lua
   require(game.ServerStorage.INSTALLERS_v114.NewGunsAnim)("uninstall")
   ```
   Puis supprime le dossier `ServerStorage ▸ GUNANIMS_v114` (les anciennes animations, remplacées).
2. Insère les nouvelles animations : clic droit sur `ServerStorage` ▸ **Insert from File…** ▸ `livrables/GUNANIMS_v115.rbxm`.
3. Insère `INSTALLERS_v115.rbxmx` dans `ServerStorage`, puis :
   ```lua
   require(game.ServerStorage.INSTALLERS_v115.NewGunsAnim)("check")
   ```
   ```lua
   require(game.ServerStorage.INSTALLERS_v115.NewGunsAnim)()
   ```
   Pour tout retirer :
   ```lua
   require(game.ServerStorage.INSTALLERS_v115.NewGunsAnim)("uninstall")
   ```
- Relancer l'installation ne crée **aucun doublon** (« déjà installé »).
- **Un seul point d'annulation** (Ctrl+Z annule tout). Lignes `[OK]` / `[ERREUR]` + un RÉSUMÉ ; une erreur sur une arme ou sur le coil n'arrête pas le reste.
- Copies d'origine des scripts modifiés : `ServerStorage ▸ BACKUP_NewGunsAnim_v2`.

## 2. Ce qui est CRÉÉ
| Chemin (Explorer) | Quoi |
|---|---|
| `ServerStorage ▸ NewGuns ▸ Honeybadger / Mk47 mutant / Barrett M82A1` | Les 3 armes (comme en v114, Barrett avec ses nouvelles stats) |
| `ServerStorage ▸ RegenCoil` | 🆕 Le Regen Coil : la pièce `Handle` (mesh + son `CoilSound`), particules vertes `RegenFX`, script serveur `RegenServer`. Prise et icône copiées de ton `Gravity Coil` |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnimator` | Joue les animations et les sons (que de l'image et du son) |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnimConfig` | **Le seul fichier à régler** : Ids publiés, sons, 🆕 recul caméra par arme (`C.Recoil`), 🆕 délai avant de pouvoir tirer après la sortie (`C.ReadyAt`) |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunTypes` | Le « cerveau » par type (tir, visée, sons) |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnims` | Les 87 KeyframeSequences (le dossier `GUNANIMS_v115` déplacé et renommé) |
| `StarterPlayer ▸ StarterPlayerScripts ▸ GunAnimObserver` | Sons + chargeur des armes animées des **autres** joueurs |
| `ServerStorage ▸ NewGunsAnim_Sources ▸ RegenCoil_Handle` | 🆕 copie de la pièce du coil (pour pouvoir réinstaller après avoir supprimé le gros modèle) |

## 3. Ce qui est MODIFIÉ (et pourquoi)
| Script | Changement |
|---|---|
| `WeaponSystem ▸ WeaponController` | Les mêmes 8 branchements que la v114 (`if Extra.GA then … end`). 🆕 À la sortie d'une arme animée : tir / rechargement bloqués jusqu'au relâchement du levier. **Toutes tes autres armes : rien ne change** |
| `WeaponSystem ▸ WeaponServer` | Munitions vérifiées par le serveur (comme v114) |
| `ReplicatedStorage ▸ AnimLive` | Visée et fenêtre d'éjection calculées à la fabrication gardées (comme v114) |
| `ServerScriptService ▸ tp1v1 new gestion` | L'arène trouve les armes dans `ServerStorage ▸ NewGuns` (comme v114) |
| 🆕 `ReplicatedStorage ▸ StreakRewardsConfig` | Les 6 récompenses permanentes remplacées (voir §4) |
| 🆕 `ServerScriptService ▸ Streak system (+rewards)` | 2 lignes : la streak cherche aussi les armes dans `ServerStorage ▸ NewGuns` (au moment de réclamer, et pour donner l'objet) |

## 4. 🏆 Streak : nouvelles récompenses permanentes
| Jour | Avant | Maintenant |
|---|---|---|
| 40 | Slap Hand (objet) | **Regen Coil** (objet, dans le sac, redonné à chaque réapparition) |
| 50 | ShotGun (arme 1v1) | **Honey Badger** (arme 1v1) |
| 60 | Speed Coil (objet) | — (plus de récompense) |
| 75 | AK47 (arme 1v1) | **Mk47 Mutant** (arme 1v1) |
| 90 | Gravity Coil (objet) | — (plus de récompense) |
| 100 | Minigun (arme 1v1) | **Barrett M82A1** (arme 1v1) |

- Comme avant : gardées **tant que la streak tient**, retirées si elle est perdue.
- 4 objets pour 6 cases → les jours 60 et 90 n'ont plus rien. Pour changer de jour, modifie juste le numéro entre crochets dans `StreakRewardsConfig`.
- 🖼️ **Images provisoires** (je n'ai pas d'image de ces objets) : Regen Coil = image du Gravity Coil, Honey Badger et Mk47 = image de l'AK47, Barrett = image du Minigun. Remplace `image = "rbxassetid://…"` sur chaque ligne par l'image de ton choix.

## 5. 🗑️ Supprimer le gros modèle « new guns and regen coil. » (après l'installation)
L'installeur garde une copie des 3 modèles **et de la pièce du Regen Coil** dans `ServerStorage ▸ NewGunsAnim_Sources` (jamais retirée).
Quand tout marche, tu peux supprimer `Workspace ▸ new guns and regen coil.` en entier.
**À retirer aussi** : les armes de la v113 restées dans `StarterPack` (anciens « Honeybadger », « Mk47 mutant », « Barrett M82A1 » **sans animation**).

## 6. Ce qui est SUPPRIMÉ
**Rien.** À la désinstallation : `NewGuns` et `RegenCoil` retirés (Ctrl+Z possible), les animations retournent dans `ServerStorage ▸ GUNANIMS_v115`, la streak et les scripts redeviennent comme avant.

## 7. ⭐ Publier les animations (obligatoire pour le VRAI jeu)
⚠️ **Les animations ont changé** : si tu avais déjà publié celles de la v114, il faut **republier** (les anciens Ids montreraient l'ancienne tenue).
Dans Studio tout marche sans rien publier. Pour les serveurs publiés :
1. `ReplicatedStorage ▸ WeaponSystem ▸ GunAnims ▸ <arme>` : clic droit sur chaque KeyframeSequence ▸ **Save to Roblox…** (même propriétaire que le jeu).
2. Colle le numéro dans `GunAnimConfig`, à la ligne du même nom (ex. `FP_ReloadTac = "123456"`).
3. Une arme s'active dès que ses `FP_Idle` **et** `TP_Idle` sont remplis.
4. L'animation `Equip` (sortie courte) n'est plus utilisée : inutile de la publier.

## 8. 📋 Tableau par arme
| | Honey Badger | Barrett M82A1 | Mk47 Mutant |
|---|---|---|---|
| Sortie (armement, à chaque fois) | 1,25 s (tir possible à 0,72 s) | 2,7 s (tir possible à 1,65 s) | 1,40 s (tir possible à 0,72 s) |
| Rechargement tactique / à vide | 2,0 s / 2,5 s | **4,4 s / 5,5 s** | 2,4 s / 2,9 s |
| Recul (animation) | 0,10 stud vers l'arrière, 0,7° vers le haut | 0,42 stud vers l'arrière, 3° vers le haut | 0,13 stud vers l'arrière, 1,1° vers le haut, canon à droite |
| Recul caméra par tir | 0,15° | 0,9° | 0,22° |
| Stats | 25 dégâts · 13 tirs/s · 30/510 | **300 dégâts · 3/150** · 1 tir / 0,6 s · portée 2000 | 29 dégâts · 10 tirs/s · 30/510 |
| Repères Barrett | sortie : ChargePull 1,30 · ChargeRelease 1,55 — tactique : MagRelease 0,78 · MagOut 1,07 · MagDrop 1,50 · MagShow 2,05 · MagIn 3,17 · MagTap 3,27 — à vide : … MagIn 3,30 · ChargePull 4,02 · ChargeRelease 4,27 | | |

Table complète des repères : `livrables/summary.json`. Tout est réglable : `Stats` de chaque arme (dégâts, chargeur…), `GunAnimConfig` (recul caméra, délai de sortie, sons).

## 9. ✅ Liste de tests en jeu
1. `("check")` puis `()` → « 3 arme(s) animée(s) fabriquée(s), 0 erreur(s) · animations OK · Regen Coil OK ».
2. **3e personne** (glisse les armes dans `StarterPack`) : arme **horizontale**, bras gauche **près du corps**, main sur le garde-main devant le chargeur.
3. **1re personne** : exactement comme la v114 (sauf le recul).
4. Tir : la vue ne monte presque pas, l'arme recule vers toi ; chaque arme a un recul différent.
5. Range / ressors une arme plusieurs fois : le levier est tiré **à chaque fois** ; impossible de tirer avant qu'il soit relâché.
6. Barrett : 3 balles, un tir au corps tue un joueur à 100 PV, rechargement long.
7. Regen Coil (glisse `ServerStorage ▸ RegenCoil` dans `StarterPack`) : perds des PV, sors le coil → +3 PV/s, particules vertes ; range-le → ça s'arrête.
8. Streak : réclame les jours 40 / 50 / 75 / 100 (compte de test) → Regen Coil dans le sac, armes en arène 1v1.
9. Tes anciennes armes : **exactement comme avant**.

## 10. ⚠️ Points incertains
- **Barrett en visée** : ta lunette plein écran cache le viewmodel (comme ton Sniper).
- **Bras R6** : le bras est un bloc rigide qui ne se plie pas ; en 3e personne il part de la poitrine (comme la prise classique de ton AK47) plutôt que de l'épaule.
- Les **dégâts réels** dépendent aussi de tes autres scripts (bouclier, multiplicateurs…) : 300 tue à 100 PV si rien d'autre ne les réduit.

## 11. 📦 Fichiers livrés (`installers/NewGunsAnim2/livrables/`)
| Fichier | Quoi |
|---|---|
| `GUNANIMS_v115.rbxm` | Les 87 animations dans UN dossier (à insérer avant l'installation) |
| `animations/<Arme>_<FP/TP>_<Nom>.rbxm` | Les mêmes, une par fichier |
| `blend/<Arme>_<FP/TP>.blend` | Fichiers Blender (toutes les animations à la suite, repères nommés) |
| `rendus/*.jpg` | Planches d'images : tenue 3e personne (vue 3/4 et de côté), tirs, sorties, rechargements |
| `summary.json` | Durée, boucle, priorité et repères de chaque animation |
