# 🔫 NewGuns (paquet v113) — 129 nouvelles armes + streak + Regen Coil

## Installation (jeu arrêté, Barre de commande, une ligne)
```lua
require(game.ServerStorage.INSTALLERS_v113.NewGuns)("check")      -- vérifie sans rien changer
require(game.ServerStorage.INSTALLERS_v113.NewGuns)()               -- installe
require(game.ServerStorage.INSTALLERS_v113.NewGuns)("uninstall")  -- retire tout
```
- Relancer l'installation ne crée **aucun doublon** (« déjà installé »).
- Tout se fait dans **un seul point d'annulation** (Ctrl+Z annule tout).
- Chaque arme est fabriquée dans sa propre protection : une ligne `[OK]` ou `[ERREUR]` par arme, puis un **RÉSUMÉ**.
- Copies d'origine des scripts modifiés : `ServerStorage ▸ BACKUP_NewGuns_v1`.

## Ce qui est CRÉÉ
| Chemin (Explorer) | Quoi |
|---|---|
| `ReplicatedStorage ▸ WeaponSystem ▸ GunTypes` | Le « cerveau » par TYPE : tir, animations 1re + 3e personne, visée par viseur, sons |
| `ServerStorage ▸ NewGuns ▸ <129 Tools>` | Les armes. Chacune : `Handle`, `Flash`, `Part ▸ Body` (le modèle), `Receiver`, `WeaponHud`, `Recoil`, et 4 scripts : `Stats`, `GunClient`, `GunServer`, `GunWeld` |
| `ServerStorage ▸ RegenCoil` | Copie du Regen Coil avec le script serveur `new regen` + particules `Handle ▸ RegenFX` |

## Ce qui est MODIFIÉ (et pourquoi)
| Script | Changement |
|---|---|
| `ReplicatedStorage ▸ WeaponSystem ▸ WeaponController` | Mode de tir **Rafale** (un clic = N coups). Le rechargement est **annoncé au serveur** (seulement pour les armes qui le demandent) |
| `ReplicatedStorage ▸ WeaponSystem ▸ WeaponServer` | **Munitions vérifiées par le serveur** pour les nouvelles armes : 1 tir = 1 balle, pas de dégâts sans vrai tir, rechargement qui doit durer assez. Le lance-roquette est reconnu comme explosif (comme le RPG) |
| `ReplicatedStorage ▸ AnimLive` | Si rien n'est publié dans l'Anim Studio pour une nouvelle arme, la visée calculée à la fabrication est gardée (avant : elle était effacée) |
| `ReplicatedStorage ▸ StreakRewardsConfig` | 4 armes **pour toujours** : jours 30, 45, 65, 80 |
| `ServerScriptService ▸ Streak system (+rewards)` | Sauvegarde à part des armes « pour toujours » (restent même si la streak repart à 0) |
| `ServerScriptService ▸ tp1v1 new gestion` | L'arène trouve aussi les armes dans `ServerStorage ▸ NewGuns` |

## Ce qui est SUPPRIMÉ
**Rien.** Les modèles de `Workspace ▸ new guns and regen coil.` ne sont pas touchés. L'ancien script du Regen Coil est **désactivé** dans la copie, pas supprimé.
Tes anciennes armes (AK47, Deagle, ShotGun, Sniper, RPG, Minigun…) ne changent pas : la rafale et les munitions serveur ne s'appliquent qu'aux nouvelles armes.

## Animations par type (1re ET 3e personne)
| Famille | Reprise de | Rechargement | À vide (variante) | Autres |
|---|---|---|---|---|
| Fusil (AR, rafale, combat, DMR, mitrailleuse, pompe auto) | AK47 | tactique (sans culasse) | complet + culasse | armement à la sortie, inspection |
| SMG | AutoPistol | tactique | complet + culasse | armement, inspection |
| Pistolet | Deagle | tactique | complet + glissière | inspection |
| Revolver | Magnum | barillet | — | inspection |
| Sniper (verrou) | Sniper | verrou balle par balle | — | verrou après chaque tir |
| Anti-matériel | Sniper + chargeur | chargeur | complet | armement |
| Pompe | ShotGun | cartouche par cartouche (annulable en tirant) | — | pompe après chaque tir |
| Lance-roquette | RPG | roquette | — | roquette visible dans le tube |
Visée (ADS), sprint, idle et inspection (touche V) : tous les types. Tu changes une animation dans `GunTypes` → tout le type suit.

## Visée par viseur (sensibilité réduite en visée)
| Viseur | Champ de vision | Sensibilité |
|---|---|---|
| Iron | celui du type | × 0,75 |
| RedDot | 56 | × 0,68 |
| Holo | 55 | × 0,66 |
| X2 | 42 | × 0,48 |
| X3 | 34 | × 0,40 |
| X4 | lunette plein écran (30) | × 0,32 |
| Sniper | lunette plein écran (22) | × 0,22 |

## Changer une arme
Ouvre `ServerStorage ▸ NewGuns ▸ <arme> ▸ Stats` : dégâts, cadence, chargeur, viseur, son de tir (Id). C'est le seul endroit à toucher.

## Choisir les armes de la streak
`ReplicatedStorage ▸ StreakRewardsConfig`, lignes `[30] [45] [65] [80]` : remplace `toolName` par le nom exact d'une arme de `ServerStorage ▸ NewGuns` (et `label`, `image`).

## ✅ Liste de tests (Play Solo puis serveur à 2 joueurs)
1. Barre de commande : `("check")` puis `()` → RÉSUMÉ « 129 arme(s), 0 erreur(s) · Regen Coil OK ».
2. Relancer `()` → « déjà installé » (pas de doublon).
3. Glisse 5 armes de types différents (ex. `MP5`, `Ak-47`, `Desert Eagle`, `Spas 12`, `M200`) dans `StarterPack`, lance Play :
   - l'arme est **dans la main** (pas dans le corps, pas à l'envers) en 1re et 3e personne ;
   - sortie, tir, rechargement normal ET à vide, visée (clic droit), sprint, inspection (V) ;
   - pistolet / fusil : 1 clic = 1 coup ; SMG / fusil d'assaut : tir continu ;
   - `An-94` : 1 clic = 2 coups ; `Spas 12` : pompe après chaque tir ; `M200` : verrou après chaque tir + lunette plein écran ;
   - `Panzerfaust 3` : roquette visible, explosion, dégâts.
4. Vide un chargeur, puis la réserve : plus de tir possible (le serveur bloque aussi).
5. 1v1 : arme reçue grâce à la streak → elle apparaît en arène.
6. Streak : `_G.Flame.SetStreak("TonNom", 30)` → réclame le jour 30 → `_G.Flame.SetStreak("TonNom", 1)` → l'arme reste (pour toujours). Quitte / reviens → elle est toujours là.
7. Regen Coil : mets `ServerStorage ▸ RegenCoil` dans `StarterPack`, perds des PV → +3 PV/s avec particules vertes, rien quand tu le ranges, rien au-dessus du max.
8. Désinstalle `("uninstall")` → tout revient comme avant.
(Pense à retirer de `StarterPack` les armes de test.)

## ⚠️ Points incertains
- **Placement dans la main et visée** : calculés depuis la forme de chaque modèle (règles mesurées sur tes armes). Quelques armes peuvent être un peu décalées → réglage fin dans l'Anim Studio (TuneADS / repère d'œil), ou `ADS` / `Client` dans `Stats`.
- **Sens des modèles** : déduit de la lunette et du poids. Si une arme est à l'envers, dis-moi son nom.
- **Taille** : armes longues ×0,73, pistolets ×1,15, 9 studs max (Anzio 20mm réduit).
- **Images de la streak** : provisoires (icônes de tes armes actuelles).
- **Noms inventés** : Model (mesh 9132817089) → « Strix AR » ; Model (mesh 9128281727) → « Kodiak LMG ». Corrigés : Deagle → « Desert Eagle », « Acuuracy… » → « Accuracy International AX50 », « Itacha » → « Ithaca Mag-10 ».
- **Regen Coil** : rangé dans ServerStorage ; à toi de le mettre en vente / en récompense.
- **Rechargement plus rapide publié dans l'Anim Studio** pour une nouvelle arme : le serveur attend au moins 70 % du temps prévu dans `Stats`. Si tu accélères beaucoup un rechargement, baisse aussi `Reload` dans `Stats`.

## 📋 Les 129 armes
| # | Arme | Type | Tir | Viseur | Dégâts | Tirs/s | Chargeur | Réserve | Tête ×| Recharge (s) | Streak |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Beretta 92fs | Pistolet | Semi | Iron | 34 | 5.0 | 15 | 600 | 1.8 | 1.7 | — |
| 2 | Beretta M1951 | Pistolet | Semi | Iron | 38 | 5.0 | 8 | 600 | 1.8 | 1.7 | — |
| 3 | Desert Eagle | Pistolet | Semi | Iron | 48 | 3.0 | 7 | 600 | 1.8 | 1.7 | — |
| 4 | FNX-45 | Pistolet | Semi | Iron | 37 | 5.0 | 15 | 600 | 1.8 | 1.7 | — |
| 5 | Five-seven | Pistolet | Semi | Iron | 30 | 6.0 | 20 | 600 | 1.8 | 1.7 | — |
| 6 | Glock 17 | Pistolet | Semi | Iron | 32 | 6.0 | 17 | 600 | 1.8 | 1.7 | — |
| 7 | M1911 | Pistolet | Semi | Iron | 40 | 5.0 | 7 | 600 | 1.8 | 1.7 | — |
| 8 | MP443 | Pistolet | Semi | Iron | 34 | 5.0 | 17 | 600 | 1.8 | 1.7 | — |
| 9 | PB | Pistolet | Semi | Iron | 30 | 5.0 | 8 | 600 | 1.8 | 1.7 | — |
| 10 | PM Makarov | Pistolet | Semi | Iron | 30 | 5.0 | 8 | 600 | 1.8 | 1.7 | — |
| 11 | USP | Pistolet | Semi | Iron | 36 | 5.0 | 12 | 600 | 1.8 | 1.7 | — |
| 12 | Stechkin APS | Pistolet auto | Auto | Iron | 15 | 12.0 | 20 | 600 | 1.7 | 1.8 | — |
| 13 | Chiappa Rhino | Revolver | Semi | Iron | 60 | 2.5 | 6 | 600 | 1.8 | 2.3 | — |
| 14 | Manurhin Mr93 | Revolver | Semi | Iron | 60 | 2.5 | 6 | 600 | 1.8 | 2.3 | — |
| 15 | Mateba 2006m | Revolver | Semi | Iron | 64 | 2.5 | 6 | 600 | 1.8 | 2.3 | — |
| 16 | S&W 29 | Revolver | Semi | Iron | 68 | 2.2 | 6 | 600 | 1.8 | 2.3 | — |
| 17 | Taurus Raging Judge | Revolver | Semi | Iron | 14×6 | 2.0 | 5 | 600 | 1.8 | 2.3 | — |
| 18 | Colt 9mm | SMG | Auto | Iron | 16 | 12.0 | 32 | 510 | 1.7 | 2.2 | — |
| 19 | Danuvia 43M | SMG | Auto | Iron | 17 | 11.0 | 40 | 510 | 1.7 | 2.2 | — |
| 20 | FN P-90 | SMG | Auto | Iron | 14 | 15.0 | 50 | 510 | 1.7 | 2.2 | — |
| 21 | IMI UZI | SMG | Auto | Iron | 17 | 10.0 | 32 | 510 | 1.7 | 2.2 | — |
| 22 | Kriss Vector | SMG | Auto | Iron | 14 | 18.0 | 25 | 510 | 1.7 | 2.2 | — |
| 23 | MP5 | SMG | Auto | Iron | 16 | 13.0 | 30 | 510 | 1.7 | 2.2 | jour 30 (pour toujours) |
| 24 | MP5SD | SMG | Auto | Iron | 15 | 13.0 | 30 | 510 | 1.7 | 2.2 | — |
| 25 | MP7 | SMG | Auto | Iron | 14 | 15.0 | 40 | 510 | 1.7 | 2.2 | — |
| 26 | MP9 | SMG | Auto | Iron | 14 | 16.0 | 30 | 510 | 1.7 | 2.2 | — |
| 27 | Sig MPX | SMG | Auto | Iron | 15 | 14.0 | 30 | 510 | 1.7 | 2.2 | — |
| 28 | vz 26 | SMG | Auto | Iron | 17 | 11.0 | 32 | 510 | 1.7 | 2.2 | — |
| 29 | A-545 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 30 | A91 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 31 | AAI ACR | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 32 | AEK 971 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 33 | AEK-918G | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 34 | AG-043 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 35 | AKM | Fusil d'assaut | Auto | Iron | 28 | 9.0 | 30 | 510 | 2.0 | 2.4 | — |
| 36 | AKS-74U | Fusil d'assaut | Auto | Iron | 24 | 12.0 | 30 | 510 | 2.0 | 2.4 | — |
| 37 | AMB-17 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 38 | AMD-65 | Fusil d'assaut | Auto | Iron | 28 | 9.0 | 30 | 510 | 2.0 | 2.4 | — |
| 39 | APS | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 40 | AR-18 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 41 | AS VAL | Fusil d'assaut | Auto | Iron | 25 | 13.0 | 20 | 510 | 2.0 | 2.4 | — |
| 42 | AUG A-3 | Fusil d'assaut | Auto | Iron | 26 | 11.0 | 30 | 510 | 2.0 | 2.4 | — |
| 43 | Ak-109 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 44 | Ak-47 | Fusil d'assaut | Auto | Iron | 28 | 9.0 | 30 | 510 | 2.0 | 2.4 | — |
| 45 | Ak-74 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 46 | Beretta ARX-160 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 47 | C7A2 | Fusil d'assaut | Auto | X3 | 26 | 12.0 | 30 | 510 | 2.0 | 2.4 | — |
| 48 | CZ 805 Bren | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 49 | Colt ACR | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 50 | DT MDR-C | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 51 | FAMAS | Fusil d'assaut | Auto | Iron | 24 | 15.0 | 25 | 510 | 2.0 | 2.4 | — |
| 52 | FB Beryl | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 53 | G36 | Fusil d'assaut | Auto | X3 | 26 | 12.0 | 30 | 510 | 2.0 | 2.4 | — |
| 54 | HK XM8 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 55 | HK33 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 56 | HK416 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | jour 65 (pour toujours) |
| 57 | Honeybadger | Fusil d'assaut | Auto | Iron | 25 | 13.0 | 30 | 510 | 2.0 | 2.4 | — |
| 58 | Howa Type-89 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 59 | IMI Galil | Fusil d'assaut | Auto | Iron | 27 | 10.0 | 35 | 510 | 2.0 | 2.4 | — |
| 60 | IWI ACE | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 61 | Kalashnikov SR-1 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 62 | L85A2 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 63 | M16A1 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 64 | M4A4 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 65 | Mk47 mutant | Fusil d'assaut | Auto | Iron | 29 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 66 | Strix AR | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 67 | OTs Groza | Fusil d'assaut | Auto | Iron | 27 | 10.0 | 20 | 510 | 2.0 | 2.4 | — |
| 68 | Perun X16 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 69 | STG-44 | Fusil d'assaut | Auto | Iron | 29 | 8.0 | 30 | 510 | 2.0 | 2.4 | — |
| 70 | Scar L | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 71 | TKB-0146 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 72 | TKB-408 | Fusil d'assaut | Auto | Iron | 26 | 10.0 | 30 | 510 | 2.0 | 2.4 | — |
| 73 | Type-86 | Fusil d'assaut | Auto | Iron | 26 | 11.0 | 30 | 510 | 2.0 | 2.4 | — |
| 74 | Vz.58 | Fusil d'assaut | Auto | Iron | 28 | 12.0 | 30 | 510 | 2.0 | 2.4 | — |
| 75 | An-94 | Rafale | Rafale | Iron | 30 | 18.0 | 30 | 510 | 2.0 | 2.4 | — |
| 76 | ASH 12.7 | Fusil de combat | Auto | Iron | 40 | 6.0 | 10 | 400 | 2.0 | 2.6 | — |
| 77 | Ak-308 | Fusil de combat | Auto | Iron | 34 | 7.0 | 20 | 400 | 2.0 | 2.6 | — |
| 78 | B&T APC-308 | Fusil de combat | Auto | Iron | 34 | 7.0 | 20 | 400 | 2.0 | 2.6 | — |
| 79 | Beretta ARX-200 | Fusil de combat | Auto | Iron | 34 | 7.0 | 20 | 400 | 2.0 | 2.6 | — |
| 80 | FN FAL | Fusil de combat | Auto | Iron | 35 | 7.0 | 20 | 400 | 2.0 | 2.6 | — |
| 81 | HCAR | Fusil de combat | Auto | Iron | 34 | 8.0 | 20 | 400 | 2.0 | 2.6 | — |
| 82 | HK G3 | Fusil de combat | Auto | Iron | 35 | 9.0 | 20 | 400 | 2.0 | 2.6 | — |
| 83 | Zastava M17 | Fusil de combat | Auto | Iron | 34 | 7.0 | 20 | 400 | 2.0 | 2.6 | — |
| 84 | Dragunov MA | DMR | Semi | Iron | 60 | 3.0 | 10 | 300 | 2.0 | 2.6 | — |
| 85 | FD338 | DMR | Semi | Iron | 74 | 3.0 | 10 | 300 | 2.0 | 2.6 | — |
| 86 | HK417 | DMR | Semi | Iron | 60 | 3.0 | 20 | 300 | 2.0 | 2.6 | — |
| 87 | M14 EBR | DMR | Semi | Iron | 58 | 3.0 | 20 | 300 | 2.0 | 2.6 | — |
| 88 | PSG-1 | DMR | Semi | Sniper | 70 | 3.5 | 5 | 300 | 2.0 | 2.6 | — |
| 89 | SL-9 | DMR | Semi | Iron | 60 | 3.0 | 10 | 300 | 2.0 | 2.6 | — |
| 90 | SR-25 | DMR | Semi | Iron | 60 | 3.0 | 20 | 300 | 2.0 | 2.6 | — |
| 91 | SVD | DMR | Semi | Sniper | 65 | 3.0 | 10 | 300 | 2.0 | 2.6 | — |
| 92 | SVDK | DMR | Semi | Iron | 72 | 3.0 | 10 | 300 | 2.0 | 2.6 | — |
| 93 | SVDM | DMR | Semi | Iron | 60 | 3.0 | 10 | 300 | 2.0 | 2.6 | — |
| 94 | SVDS | DMR | Semi | Iron | 60 | 3.0 | 10 | 300 | 2.0 | 2.6 | — |
| 95 | SVU | DMR | Semi | Iron | 58 | 4.0 | 10 | 300 | 2.0 | 2.6 | — |
| 96 | VSK 94 | DMR | Semi | Iron | 48 | 5.0 | 20 | 300 | 2.0 | 2.6 | — |
| 97 | VSS Vintorez | DMR | Semi | Sniper | 45 | 5.0 | 20 | 300 | 2.0 | 2.6 | — |
| 98 | Wa 2000 | DMR | Semi | Sniper | 72 | 3.0 | 6 | 300 | 2.0 | 2.6 | — |
| 99 | Accuracy International AX50 | Sniper (verrou) | Verrou | Sniper | 140 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 100 | Anzio 20mm | Sniper (verrou) | Verrou | Sniper | 160 | 0.7 | 3 | 150 | 2.0 | 3.4 | — |
| 101 | Barrett M99 | Sniper (verrou) | Verrou | Sniper | 145 | 1.1 | 1 | 150 | 2.0 | 2.0 | — |
| 102 | Bushmaster Ba-50 | Sniper (verrou) | Verrou | X3 | 135 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 103 | DSR-1 | Sniper (verrou) | Verrou | Iron | 120 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 104 | L118a1 | Sniper (verrou) | Verrou | Sniper | 125 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 105 | M200 | Sniper (verrou) | Verrou | Sniper | 125 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 106 | M24A2 | Sniper (verrou) | Verrou | Sniper | 115 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 107 | McMillan CS5 | Sniper (verrou) | Verrou | Sniper | 125 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 108 | PGM Hecate II | Sniper (verrou) | Verrou | Sniper | 140 | 0.9 | 7 | 150 | 2.0 | 2.8 | — |
| 109 | Sako TRG-42 | Sniper (verrou) | Verrou | Sniper | 125 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 110 | Savage Arms Axis II | Sniper (verrou) | Verrou | Sniper | 110 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 111 | Serbu BFG 50 | Sniper (verrou) | Verrou | Sniper | 145 | 1.1 | 1 | 150 | 2.0 | 2.0 | — |
| 112 | Snipex Alligator | Sniper (verrou) | Verrou | X4 | 150 | 0.8 | 5 | 150 | 2.0 | 2.8 | — |
| 113 | Snipex T-rex | Sniper (verrou) | Verrou | Sniper | 150 | 0.8 | 5 | 150 | 2.0 | 2.8 | — |
| 114 | Steyr Scout | Sniper (verrou) | Verrou | X4 | 105 | 1.1 | 5 | 150 | 2.0 | 2.8 | — |
| 115 | Truvelo CMS 20 | Sniper (verrou) | Verrou | X3 | 150 | 0.8 | 5 | 150 | 2.0 | 2.8 | — |
| 116 | Zastava black arrow | Sniper (verrou) | Verrou | Sniper | 140 | 0.9 | 5 | 150 | 2.0 | 2.8 | — |
| 117 | Barrett M82A1 | Anti-matériel | Semi | Sniper | 110 | 1.7 | 10 | 150 | 2.0 | 3.2 | jour 80 (pour toujours) |
| 118 | OSV-96 | Anti-matériel | Semi | Iron | 110 | 1.7 | 5 | 150 | 2.0 | 3.2 | — |
| 119 | Mossberg 590 | Pompe | Pompe | Iron | 15×12 | 1.8 | 8 | 250 | 1.5 | 0.5/cart. | — |
| 120 | Spas 12 | Pompe | Pompe | Iron | 15×12 | 2.0 | 8 | 250 | 1.5 | 0.5/cart. | jour 45 (pour toujours) |
| 121 | Armsel Striker | Pompe semi-auto | Semi | Iron | 12×10 | 2.9 | 12 | 250 | 1.5 | 0.45/cart. | — |
| 122 | Benelli M4 | Pompe semi-auto | Semi | Iron | 12×10 | 3.1 | 7 | 250 | 1.5 | 0.45/cart. | — |
| 123 | Ithaca Mag-10 | Pompe semi-auto | Semi | Iron | 14×10 | 2.5 | 3 | 250 | 1.5 | 0.45/cart. | — |
| 124 | AA-12 | Pompe auto | Auto | Iron | 10×8 | 5.0 | 20 | 250 | 1.5 | 2.6 | — |
| 125 | K3 | Mitrailleuse | Auto | Iron | 22 | 12.0 | 100 | 500 | 1.7 | 4.2 | — |
| 126 | Kodiak LMG | Mitrailleuse | Auto | Iron | 24 | 11.0 | 100 | 500 | 1.7 | 4.2 | — |
| 127 | PKM | Mitrailleuse | Auto | Iron | 28 | 10.0 | 100 | 500 | 1.7 | 4.2 | — |
| 128 | Ultimax 100 | Mitrailleuse | Auto | Iron | 22 | 10.0 | 100 | 500 | 1.7 | 4.2 | — |
| 129 | Panzerfaust 3 | Lance-roquette | Roquette | Launcher | 200 | 8.0 | 1 | 1000 | 1.0 | 3.0 | — |
