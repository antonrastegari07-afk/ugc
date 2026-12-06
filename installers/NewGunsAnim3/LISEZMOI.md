# 🔫 NewGunsAnim v3 (paquet v116) — 3 armes ANIMÉES + Regen Coil + streak à vie + Mk47 du top kills

Honey Badger · Barrett M82A1 · Mk47 Mutant, avec de **vraies animations** (bras + arme + chargeur + culasse),
en **1re personne** et en **3e personne**, + le **Regen Coil**, + les **récompenses permanentes de la streak**.

## 0. Ce qui change par rapport à la v115
| Demande | Ce qui a été fait |
|---|---|
| Tirer pendant la clanche de sortie | Plus aucun blocage : tu peux tirer **tout de suite**. Le tir **coupe l'animation** de sortie avec un fondu court (0,15 s), donc c'est fluide. Pareil pour l'inspection |
| Barrett : clanche entre chaque tir | 🆕 Animation **« Cycle »** (1re + 3e personne) : 0,3 s après le coup, la main gauche passe par-dessus l'arme, tire le levier et le relâche (1,2 s). **On ne peut pas tirer pendant le geste.** Cadence réelle ≈ **1 tir / 1,5 s**. Pendant le geste, la visée se coupe (elle revient si tu tiens toujours le clic droit) |
| Douille du Barrett | Elle sort **quand le levier recule** (pendant la clanche), plus au moment du tir |
| Inspection | Touche **V**, seulement sur les **3 armes animées** (tes autres armes : V ne fait toujours rien). Ligne **« V  Inspect »** ajoutée dans l'affichage des contrôles de ces 3 armes |
| Regen Coil | **10× plus rapide** : +30 PV/s (6 PV toutes les 0,2 s) → 100 PV en ~3 s. Avant : +3 PV/s |
| Streak | Honey Badger au **jour 65** · Regen Coil 40 · Barrett 100. Le Mk47 n'est plus dans la streak |
| Mk47 = récompense du classement | Les joueurs dans le **top 100 du classement des kills** (celui qui est affiché) reçoivent le **Mk47 Mutant en 1v1**. S'ils sortent du top, ils ne l'ont plus au 1v1 suivant |
| Récompenses permanentes à vie | Une fois récupérée, la récompense permanente est gardée **pour toujours**, même si la streak est perdue. Elle reste **marquée comme récupérée** (✓ vert) et ne peut pas être réclamée deux fois. Texte de l'info (« ? ») et message de récupération mis à jour |
| Rendus | Aucun rendu cette fois (comme demandé) |

## 1. Installation (jeu ARRÊTÉ, Barre de commande, une ligne à la fois)
1. **Retire la v115** avec SON installeur (la v116 refuse de s'installer par-dessus) :
   ```lua
   require(game.ServerStorage.INSTALLERS_v115.NewGunsAnim)("uninstall")
   ```
   Puis supprime le dossier `ServerStorage ▸ GUNANIMS_v115` (les anciennes animations, remplacées).
   Les copies des modèles restent dans `ServerStorage ▸ NewGunsAnim_Sources` : pas besoin du gros modèle du Workspace.
2. Insère les nouvelles animations : clic droit sur `ServerStorage` ▸ **Insert from File…** ▸ `livrables/GUNANIMS_v116.rbxm`.
3. Insère `INSTALLERS_v116.rbxmx` dans `ServerStorage`, puis :
   ```lua
   require(game.ServerStorage.INSTALLERS_v116.NewGunsAnim)("check")
   ```
   ```lua
   require(game.ServerStorage.INSTALLERS_v116.NewGunsAnim)()
   ```
   Pour tout retirer :
   ```lua
   require(game.ServerStorage.INSTALLERS_v116.NewGunsAnim)("uninstall")
   ```
- Relancer l'installation ne crée **aucun doublon** (« déjà installé »).
- **Un seul point d'annulation** (Ctrl+Z annule tout). Lignes `[OK]` / `[ERREUR]` + un RÉSUMÉ ; une erreur sur une arme ou sur le coil n'arrête pas le reste.
- Copies d'origine des scripts modifiés : `ServerStorage ▸ BACKUP_NewGunsAnim_v3`.
- Aucun point gagné ou perdu, rien de supprimé, aucune boucle ajoutée (le top des kills est lu dans la liste déjà construite par ton script de classements).

## 2. Ce qui est CRÉÉ
| Chemin (Explorer) | Quoi |
|---|---|
| `ServerStorage ▸ NewGuns ▸ Honeybadger / Mk47 mutant / Barrett M82A1` | Les 3 armes (Barrett : 1 tir / 1,5 s) |
| `ServerStorage ▸ RegenCoil` | Le Regen Coil (+30 PV/s, soin décidé par le serveur) |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnimator` | Joue les animations et les sons. 🆕 coupe la sortie au tir, joue la clanche du Barrett |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnimConfig` | **Le seul fichier à régler** : Ids publiés, sons, recul caméra (`C.Recoil`), 🆕 clanche du Barrett (`C.Cycle` : `Delay`, `Time`, `ShellAt`) |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunTypes` | Le « cerveau » par type. 🆕 inspection activée pour les 3 armes animées, clanche après tir du Barrett |
| `ReplicatedStorage ▸ WeaponSystem ▸ GunAnims` | Les **89** KeyframeSequences (le dossier `GUNANIMS_v116` déplacé et renommé) |
| `StarterPlayer ▸ StarterPlayerScripts ▸ GunAnimObserver` | Sons + chargeur des armes animées des **autres** joueurs |
| `ServerStorage ▸ NewGunsAnim_Sources` | Copies des modèles et de la pièce du coil (jamais retirées) |

## 3. Ce qui est MODIFIÉ (et pourquoi)
| Script | Changement |
|---|---|
| `WeaponSystem ▸ WeaponController` | Les branchements de la v115 (`if Extra.GA then … end`), **sans** le blocage à la sortie. 🆕 3 petites lignes : la clanche du Barrett lance son animation · touche **V** = inspection (seulement si l'arme est animée) · ligne **V Inspect** dans la liste des contrôles (seulement si l'arme est animée). **Toutes tes autres armes : rien ne change** |
| `WeaponSystem ▸ WeaponServer` | Munitions vérifiées par le serveur (comme v115) |
| `ReplicatedStorage ▸ AnimLive` | Comme v115 |
| `ServerScriptService ▸ tp1v1 new gestion` | L'arène trouve les armes dans `ServerStorage ▸ NewGuns` (comme v115). 🆕 au début d'un 1v1 : top 100 des kills → Mk47 Mutant ajouté aux armes du joueur |
| `ReplicatedStorage ▸ StreakRewardsConfig` | Récompenses permanentes : 40 Regen Coil · **65** Honey Badger · 100 Barrett |
| `ServerScriptService ▸ Streak system (+rewards)` | Cherche aussi les armes dans `NewGuns` (comme v115). 🆕 récompense permanente gardée **à vie** : elle n'est plus effacée au « nouveau cycle » quand la streak repart, et ne dépend plus de la streak actuelle |
| 🆕 `StarterPlayerScripts ▸ streak + Howtoplay + Settings Buttons` | 2 textes : le message « PERMANENT Reward! » dit maintenant « yours FOREVER! », et la ligne « PERMANENT Rewards » de l'info explique que c'est à vie et que ça reste marqué ✓ |
| 🆕 `ServerScriptService ▸ Leaderboards unifed` | Ajoute `_G.IsInKillTop(userId)` : regarde si le joueur est dans le top **affiché** des kills (le même top 100, reconstruit toutes les 2 min). Rien d'autre ne change |

## 4. 🏆 Streak : récompenses permanentes (à vie)
| Jour | Récompense |
|---|---|
| 40 | **Regen Coil** (objet, dans le sac, redonné à chaque réapparition) |
| 65 | **Honey Badger** (arme 1v1) |
| 100 | **Barrett M82A1** (arme 1v1) |

- Une fois **récupérée**, elle est gardée **pour toujours** (streak perdue = pas grave). La case reste ✓ verte.
- Quand la streak repart à zéro, les autres récompenses (points, spins, boosts, armes 1 jour) se re-gagnent comme avant ; les permanentes déjà prises restent prises.
- Un joueur qui avait réclamé le jour **50** ou **75** en v115 n'a plus rien sur ces jours (ce ne sont plus des récompenses) : il doit atteindre le **jour 65** pour le Honey Badger.
- Pour changer de jour : change juste le numéro entre crochets dans `StreakRewardsConfig`.
- 🖼️ Images toujours **provisoires** (remplace `image = "rbxassetid://…"`).

## 5. 🏆 Mk47 Mutant = top 100 du classement des kills
- Vérifié **côté serveur**, au début de **chaque 1v1** : dans le top → le Mk47 est dans ses armes ; plus dans le top → il ne l'a plus au 1v1 suivant (une partie déjà commencée n'est pas modifiée).
- Le top est celui de `Leaderboards unifed` (taille réglée par `topSize = 100` dans la ligne `Kills`) : si tu changes ce nombre, la récompense suit.
- Juste après le démarrage d'un serveur (~10 s), le top n'est pas encore construit : personne n'a le Mk47 pendant ce court moment.
- Pour changer d'arme : `KILL_TOP_GUN = "Mk47 mutant"` dans `tp1v1 new gestion`.

## 6. Ce qui est SUPPRIMÉ
**Rien.** À la désinstallation : `NewGuns` et `RegenCoil` retirés, les animations retournent dans `ServerStorage ▸ GUNANIMS_v116`, les scripts redeviennent comme avant. (Les jours récupérés restent dans les sauvegardes des joueurs.)

## 7. ⭐ Publier les animations (obligatoire pour le VRAI jeu)
Dans Studio tout marche sans rien publier. Pour les serveurs publiés :
1. `ReplicatedStorage ▸ WeaponSystem ▸ GunAnims ▸ <arme>` : clic droit sur chaque KeyframeSequence ▸ **Save to Roblox…** (même propriétaire que le jeu).
2. Colle le numéro dans `GunAnimConfig`, à la ligne du même nom (ex. `FP_ReloadTac = "123456"`).
3. 🆕 **Barrett** : 2 animations en plus à publier, `Barrett_FP_Cycle` et `Barrett_TP_Cycle` (lignes `FP_Cycle` / `TP_Cycle`). Les autres animations n'ont pas changé depuis la v115 : si tu les avais publiées, garde tes Ids.
4. Une arme s'active dès que ses `FP_Idle` **et** `TP_Idle` sont remplis.

## 8. 📋 Tableau par arme
| | Honey Badger | Barrett M82A1 | Mk47 Mutant |
|---|---|---|---|
| Sortie (armement, à chaque fois) | 1,25 s, **tir possible tout de suite** | 2,7 s, **tir possible tout de suite** | 1,40 s, **tir possible tout de suite** |
| Entre deux tirs | 13 tirs/s | **clanche : 0,3 s + 1,2 s** (douille à 0,53 s du geste) | 10 tirs/s |
| Rechargement tactique / à vide | 2,0 s / 2,5 s | 4,4 s / 5,5 s | 2,4 s / 2,9 s |
| Inspection (V) | 3,2 s | 4,0 s | 3,4 s |
| Stats | 25 dégâts · 30/510 | 300 dégâts · 3/150 · portée 2000 | 29 dégâts · 30/510 |
| Comment l'obtenir | streak jour 65 | streak jour 100 | top 100 des kills |

Repères de `Cycle` (Barrett) : ChargePull 0,45 · ShellEject 0,53 · ChargeRelease 0,62. Table complète : `livrables/summary.json`.

## 9. ✅ Liste de tests en jeu
1. `("check")` puis `()` → « 3 arme(s) animée(s) fabriquée(s), 0 erreur(s) · animations OK · Regen Coil OK ».
2. Sors une arme animée et **tire tout de suite** : le levier s'arrête en douceur et le coup part.
3. Barrett : tire → la main va au levier, le tire, **la douille sort à ce moment**, puis le relâche ; impossible de tirer pendant le geste. Au 3e tir (chargeur vide) : pas de clanche, il faut recharger.
4. **V** sur les 3 armes animées → inspection ; un tir la coupe. Sur tes autres armes, V ne fait rien. La ligne « V Inspect » apparaît seulement avec ces 3 armes.
5. Regen Coil : perds des PV, sors le coil → la vie remonte en ~3 s.
6. Streak (compte de test) : réclame le jour 40 / 65 / 100, puis perds la streak → l'objet et les armes restent, cases toujours ✓.
7. Classement : un joueur du top 100 des kills entre en 1v1 → il a le Mk47 ; un joueur hors du top → pas de Mk47.
8. Tes anciennes armes : **exactement comme avant**.

## 10. ⚠️ Points incertains
- J'ai compris « met le hinnet a 65 » comme **Honey Badger au jour 65** de la streak.
- Pour le Mk47, j'ai pris le classement **`Leaderboards unifed`** (top 100, celui qui remplace l'ancien). L'ancien script `KillsLeaderboard` (top 25) n'est pas utilisé.
- Les **autres joueurs** voient l'animation de clanche du Barrett, mais pour eux la douille sort encore au moment du tir (le réseau de ton contrôleur envoie la douille avec le tir).
- Le dernier tir du chargeur du Barrett ne sort pas de douille (il n'y a pas de clanche, on recharge).

## 11. 📦 Fichiers livrés (`installers/NewGunsAnim3/livrables/`)
| Fichier | Quoi |
|---|---|
| `GUNANIMS_v116.rbxm` | Les 89 animations dans UN dossier (à insérer avant l'installation) |
| `animations/<Arme>_<FP/TP>_<Nom>.rbxm` | Les mêmes, une par fichier |
| `blend/<Arme>_<FP/TP>.blend` | Fichiers Blender (toutes les animations à la suite, repères nommés) |
| `summary.json` | Durée, boucle, priorité et repères de chaque animation |
