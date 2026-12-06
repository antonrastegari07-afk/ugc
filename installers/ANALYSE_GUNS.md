# 🔫 Étape 0 — Analyse avant de coder (jeu : whole_game_20.rbxl)

## 1. Ton système de guns

**Architecture : un cerveau commun, une petite config par arme.**

| Rôle | Où | Ce que ça fait |
|---|---|---|
| Client commun | `ReplicatedStorage/WeaponSystem/WeaponController` (7 000 lignes) | Tir, viseur, recul, viewmodel 1re personne, rechargement, HUD, FX locaux |
| Serveur commun | `ReplicatedStorage/WeaponSystem/WeaponServer` | Sons, flash de bouche, traçantes, **dégâts validés** |
| Validation des tirs | `ServerScriptService/CombatSystem/HitValidator` + `WeaponSystem/CombatSettings` | Revérifie chaque touche (zone tête/corps, distance) |
| Animations publiées | `ReplicatedStorage/AnimLive` + l'éditeur `WEAPON ANIM STUDIO` (touche P, admins) | Tu animes en jeu, tu publies, l'arme prend l'animation (par nom d'arme) |
| Bras en 3e personne | `ReplicatedStorage/WeaponSystem/WeaponWeld` | Remplace les épaules R6 par 2 welds (`LeftArmWeld` / `RightArmWeld`) |

**Chaque arme = un Tool dans ServerStorage** (ex. `ServerStorage/AK47`) qui contient :
- `Handle` (invisible) avec les Sounds `FireSound`, `Reload`, `EquipSound`, `Tick`, une PointLight `Flash` et un Weld `Joint` ;
- `Part` (invisible) qui porte le modèle 3D (MeshParts soudés entre eux) ;
- `Flash` : la pièce au bout du canon (billboards du flash) ;
- `WeaponHud` (ScreenGui), `Receiver` (RemoteEvent) ;
- 3 scripts actifs, tous très courts :
  - LocalScript client → `AnimLive.Setup(WC, tool, CONFIG)` ;
  - Script serveur → `WeaponServer.Setup(tool, { MaxDamage, FireRate, Pellets, Range, HeadshotMultiplier })` ;
  - Script weld → `WeaponWeld.Setup(tool, { Left = C1, Right = C1 })`.
- Les anciens scripts (`ak47`, `Server`, `WeldArm`…) sont **désactivés** : ils restent juste là.

**La CONFIG d'une arme** (même forme pour toutes) :
- stats : `Damage`, `FireRate`, `ClipSize`, `SpareAmmo`, `FireMode` (`Auto` ou `Semi` seulement — **pas de rafale aujourd'hui**), `Pellets`, dispersion (`MinSpread` / `MaxSpread` / `DynamicSpread`), `Headshot.Multiplier` ;
- `Feel` (recul), `Idle` (respiration), `Equip` (sortie + armement `Cock`), `Reload` (`Simple`, `Keyframe` ou `Shell` balle par balle, avec `PumpAfterShot` pour la pompe) ;
- `ADS` : `FOV`, `VMOffset` **ou** un Attachment `AimPoint` dans le Handle (prioritaire), `Scope = true` + `ScopeFOV` pour une vraie lunette avec overlay (le sniper), `SensitivityScale` ;
- `FX` (traçantes, douilles).

**Les animations ne sont PAS des assets Roblox** : tout est procédural. Ce sont des poses `CFrame` par keyframes, appliquées aux welds des bras. C'est la même chose en 1re personne (viewmodel = clone du Tool + bras) et en 3e personne (welds du personnage). Il n'y a donc **rien à uploader** : je resterai sur ce système, sans KeyframeSequence (ce serait une architecture parallèle).

**Sécurité serveur actuelle :**
- ✅ dégâts plafonnés (`MaxDamage` × headshot), cadence (budget de touches / seconde), portée, équipe, HitValidator ;
- ❌ **les munitions ne sont pas vérifiées par le serveur** (chargeur et rechargement 100 % côté client, pour toutes tes armes actuelles).

**Sons :** sons de base dans le Handle de chaque arme, plus une banque `ReplicatedStorage/WeaponSounds` (95 sons : culasses, clics, chargeurs…) déjà utilisée par les rechargements.

**Réplication des animations aux autres joueurs** (`WeaponAnimationSharingConfig`) : actuellement **coupée** (`Enabled = false`). Les autres voient juste l'arme en main et les bras soudés, comme aujourd'hui.

## 2. Ton système de tools (coils)

`ServerStorage/SpeedCoil`, `Gravity Coil`, `FusionCoil` :
- un `Handle` avec SpecialMesh du coil + Sound `CoilSound` ;
- **un seul Script serveur** dans le Tool (`new speed`, `new gravity`…) ;
- l'effet est appliqué à l'équipement et retiré au déséquipement, à la mort et à la destruction du Tool ;
- **anti-cumul** : le montant appliqué est mémorisé dans un attribut du Humanoid ;
- un compteur de génération empêche une tâche en retard de réappliquer l'effet ;
- pas de cooldown, pas de RemoteEvent : le client ne déclenche rien.

## 3. Ton système de streak

- **Script :** `ServerScriptService/Streak system (+rewards)`.
- **Sauvegarde :** un seul DataStore, clé `flame:<UserId>`. Elle contient `streak`, `lastDate`, `highScore`, `recoverDeadline`, `prevStreak`, `claimed`, `tempTools` et `tzOffset`.
- **Chargement :** 4 essais. Si ça échoue, la streak est protégée et le jeu réessaie toutes les 30 s.
- **Perte :** si le joueur est absent 2 jours ou plus, il a 24 h pour racheter sa streak. Sinon elle repart à 1.
- **Récompenses** (`ReplicatedStorage/StreakRewardsConfig`) :
  - points, spins et boosts ;
  - armes 1 jour (`tempTools`) ;
  - récompenses « perm » (v107), **gardées seulement tant que la streak tient**.
- **Armes en 1v1 :** elles passent par `_G.GetStreakTempWeapons`. L'arène les prend par leur nom à la **racine de ServerStorage**.
- **À ta demande, je ne touche pas à la streak pour l'instant.** Plus tard : 3 ou 4 guns au choix, débloqués **à vie**. Il faudra une nouvelle liste `unlocked` dans la sauvegarde, avec une migration sans perte.

## 4. Le modèle « new guns and regen coil »

**Contenu :** 128 guns (dont 2 qui s'appellent juste « Model ») + 1 Tool `RegenCoil`.

**Constats importants :**
1. **Ce sont uniquement des MeshParts** (3 à 14 par gun). Il n'y a ni Handle, ni welds, ni attachments, ni viseur, ni scripts, ni sons.
2. **Les pièces sont des couches de matière, pas des pièces mécaniques.** Une couche = toutes les surfaces de la même couleur ou matière. Il n'y a donc **pas de chargeur ni de culasse séparés** : impossible d'animer le chargeur qui sort comme sur ton AK47. Le rechargement bougera l'arme et les mains, pas le chargeur.
3. **Presque tous les guns sont posés à plat sur la table, dans le même sens** (dessus de l'arme vers +X). Neuf sont tournés autrement (Barrett M82A1, M200, Snipex Alligator, Snipex T-rex, Truvelo CMS 20, Wa 2000, Zastava black arrow, Kriss Vector, vz 26). Je calcule l'orientation de chacun.
4. **Optiques :** 24 guns ont une vraie lentille (matière Glass). C'est comme ça que je repère les lunettes. Les 104 autres sont en **organes de visée simples** (iron sights).
5. **Je ne peux pas voir les meshes** : les fichiers 3D ne sont pas dans le .rbxl, et le téléchargement depuis Roblox est bloqué ici. Je travaille avec les boîtes englobantes de chaque pièce. Résultat :
   - l'orientation, la position de la main et du bout du canon seront **calculées automatiquement** ;
   - la visée (ADS) des 24 lunettes de sniper utilise l'**overlay** : l'alignement de l'œil n'y compte pas ;
   - pour les iron sights et les optiques compactes, l'alignement sera **une bonne estimation, pas parfait au pixel**. Ton Anim Studio a déjà un réglage ADS par arme (`TuneADS`, publié en direct) qui permet de le rendre parfait en quelques secondes par arme. Je préfère te le dire franchement plutôt que de promettre un alignement que je ne peux pas vérifier.
6. **RegenCoil d'origine :**
   - une boucle `while wait(1)` qui ajoute 3 PV sans limite ;
   - elle ne s'arrête jamais, même si le coil est détruit ;
   - elle peut même dépasser la vie max par endroits.

   Je la refais complètement au format de tes coils.

**Ce qui manque à CHAQUE gun pour marcher avec ton système** (je le crée) :
- les pièces `Handle`, `Part` et `Flash` ;
- les welds ;
- le `Grip` du Tool ;
- l'Attachment `AimPoint` ;
- le `WeaponHud` et le `Receiver` ;
- les 3 scripts (client, serveur, weld) ;
- les sons ;
- la config par type.

**Noms à changer** (ton arène et AnimLive cherchent les armes **par nom**) :
- `Deagle` existe déjà → le nouveau devient `Desert Eagle` ;
- les 2 « Model » sans nom → j'ai besoin de leur vrai nom (sinon `Rifle X` et `LMG X`) ;
- aucun nom ne doit contenir `_`.

### Tableau des 128 guns (type déduit du vrai modèle + viseur détecté)

| Gun | Type | Viseur | Pièces | Longueur (studs) |
|---|---|---|---|---|
| Beretta 92fs | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 4 | 1.6 |
| Beretta M1951 | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 4 | 1.6 |
| Deagle | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 2.0 |
| FNX-45 | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 4 | 1.6 |
| Five-seven | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 4 | 1.6 |
| Glock 17 | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 1.8 |
| M1911 | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 1.9 |
| MP443 | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 1.6 |
| PB | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 2.7 |
| PM Makarov | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 1.4 |
| USP | Pistolet (semi-auto) | Organes de visée (iron sights) — aucune optique détectée | 3 | 1.6 |
| Stechkin APS | Pistolet automatique | Organes de visée (iron sights) — aucune optique détectée | 4 | 1.6 |
| Chiappa Rhino | Revolver | Organes de visée (iron sights) — aucune optique détectée | 4 | 2.3 |
| Manurhin Mr93 | Revolver | Organes de visée (iron sights) — aucune optique détectée | 5 | 2.0 |
| Mateba 2006m | Revolver | Organes de visée (iron sights) — aucune optique détectée | 4 | 2.0 |
| S&W 29 | Revolver | Organes de visée (iron sights) — aucune optique détectée | 4 | 2.4 |
| Taurus Raging Judge | Revolver | Organes de visée (iron sights) — aucune optique détectée | 6 | 2.0 |
| Colt 9mm | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 4.9 |
| Danuvia 43M | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 5.5 |
| FN P-90 | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 4.5 |
| IMI UZI | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 5.6 |
| Kriss Vector | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 5.0 |
| MP5 | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 4 | 5.3 |
| MP5SD | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 5.4 |
| MP7 | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 4 | 4.5 |
| MP9 | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 5.0 |
| Sig MPX | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 4.7 |
| vz 26 | SMG (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 4.9 |
| A-545 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 6.8 |
| A91 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 5.3 |
| AAI ACR | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 9 | 6.6 |
| AEK 971 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 6.9 |
| AEK-918G | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 5.9 |
| AG-043 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 5.3 |
| AKM | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.0 |
| AKS-74U | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 5.2 |
| AMB-17 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.4 |
| AMD-65 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 7.5 |
| APS | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.0 |
| AR-18 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.6 |
| AS VAL | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.5 |
| AUG A-3 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 6.2 |
| Ak-109 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 7.2 |
| Ak-47 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 6.9 |
| Ak-74 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 6.7 |
| Beretta ARX-160 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 5.9 |
| C7A2 | Fusil d'assaut (full-auto) | Optique compacte (type ACOG/C79, lentille 0.8) → zoom x3 sans overlay | 7 | 7.4 |
| CZ 805 Bren | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 6.6 |
| Colt ACR | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 6.5 |
| DT MDR-C | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 4.5 |
| FAMAS | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 4 | 6.5 |
| FB Beryl | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.2 |
| G36 | Fusil d'assaut (full-auto) | Optique compacte (type ACOG/C79, lentille 0.9) → zoom x3 sans overlay | 6 | 7.5 |
| HK XM8 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.5 |
| HK33 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 7.3 |
| HK416 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.7 |
| Honeybadger | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 14 | 6.2 |
| Howa Type-89 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 11 | 7.3 |
| IMI Galil | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 6.9 |
| IWI ACE | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.6 |
| Kalashnikov SR-1 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 7.2 |
| L85A2 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.8 |
| M16A1 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 8 | 7.8 |
| M4A4 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 7 | 6.9 |
| Mk47 mutant | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 9 | 7.6 |
| Model (sans nom n°1) | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.8 |
| OTs Groza | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 9 | 4.1 |
| Perun X16 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 5.6 |
| STG-44 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 9 | 6.7 |
| Scar L | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 5.8 |
| TKB-0146 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.7 |
| TKB-408 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.7 |
| Type-86 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 6 | 4.3 |
| Vz.58 | Fusil d'assaut (full-auto) | Organes de visée (iron sights) — aucune optique détectée | 9 | 6.8 |
| An-94 | Fusil d'assaut (rafale) | Organes de visée (iron sights) — aucune optique détectée | 9 | 7.2 |
| ASH 12.7 | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.2 |
| Ak-308 | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.3 |
| B&T APC-308 | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 10 | 6.9 |
| Beretta ARX-200 | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 8 | 6.9 |
| FN FAL | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 10 | 7.6 |
| HCAR | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.2 |
| HK G3 | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.0 |
| Zastava M17 | Fusil de combat (7.62, full-auto lent) | Organes de visée (iron sights) — aucune optique détectée | 6 | 5.9 |
| Dragunov MA | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 6 | 5.6 |
| FD338 | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.6 |
| HK417 | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 6 | 7.3 |
| M14 EBR | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 6 | 7.3 |
| PSG-1 | Fusil de précision semi-auto (DMR) | Lunette de sniper (lentille 2.0 studs) → overlay | 6 | 7.5 |
| SL-9 | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 4 | 7.0 |
| SR-25 | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.8 |
| SVD | Fusil de précision semi-auto (DMR) | Lunette de sniper (lentille 2.4 studs) → overlay | 9 | 9.8 |
| SVDK | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 7 | 9.9 |
| SVDM | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 6 | 9.1 |
| SVDS | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 6 | 9.0 |
| SVU | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 6 | 6.3 |
| VSK 94 | Fusil de précision semi-auto (DMR) | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.5 |
| VSS Vintorez | Fusil de précision semi-auto (DMR) | Lunette de sniper (lentille 1.9 studs) → overlay | 10 | 6.7 |
| Wa 2000 | Fusil de précision semi-auto (DMR) | Lunette de sniper (lentille 2.4 studs) → overlay | 7 | 5.9 |
| Acuuracy International AX50 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.4 studs) → overlay | 10 | 9.2 |
| Anzio 20mm | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.4 studs) → overlay | 8 | 14.2 |
| Barrett M99 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.2 studs) → overlay | 6 | 8.2 |
| Bushmaster Ba-50 | Sniper à verrou (bolt-action) | Optique compacte (type ACOG/C79, lentille 0.8) → zoom x3 sans overlay | 8 | 8.3 |
| DSR-1 | Sniper à verrou (bolt-action) | Organes de visée (iron sights) — aucune optique détectée | 5 | 8.2 |
| L118a1 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.5 studs) → overlay | 5 | 8.9 |
| M200 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 1.9 studs) → overlay | 6 | 6.9 |
| M24A2 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.0 studs) → overlay | 7 | 6.5 |
| McMillan CS5 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.1 studs) → overlay | 6 | 6.8 |
| PGM Hecate II | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.3 studs) → overlay | 8 | 8.5 |
| Sako TRG-42 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.0 studs) → overlay | 8 | 7.8 |
| Savage Arms Axis II | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.0 studs) → overlay | 6 | 7.4 |
| Serbu BFG 50 | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 2.2 studs) → overlay | 6 | 7.4 |
| Snipex Alligator | Sniper à verrou (bolt-action) | Lunette moyenne/longue (lentille 1.2) → zoom x4, overlay | 6 | 10.1 |
| Snipex T-rex | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 1.9 studs) → overlay | 6 | 9.9 |
| Steyr Scout | Sniper à verrou (bolt-action) | Lunette moyenne/longue (lentille 1.4) → zoom x4, overlay | 6 | 7.2 |
| Truvelo CMS 20 | Sniper à verrou (bolt-action) | Optique compacte (type ACOG/C79, lentille 1.0) → zoom x3 sans overlay | 7 | 6.4 |
| Zastava black arrow | Sniper à verrou (bolt-action) | Lunette de sniper (lentille 1.9 studs) → overlay | 6 | 7.9 |
| Barrett M82A1 | Anti-matériel semi-auto | Lunette de sniper (lentille 2.2 studs) → overlay | 7 | 8.0 |
| OSV-96 | Anti-matériel semi-auto | Organes de visée (iron sights) — aucune optique détectée | 6 | 10.6 |
| Mossberg 590 | Fusil à pompe | Organes de visée (iron sights) — aucune optique détectée | 5 | 7.3 |
| Spas 12 | Fusil à pompe | Organes de visée (iron sights) — aucune optique détectée | 4 | 7.1 |
| Armsel Striker | Fusil à pompe semi-auto | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.2 |
| Benelli M4 | Fusil à pompe semi-auto | Organes de visée (iron sights) — aucune optique détectée | 8 | 6.2 |
| Itacha Mag-10 | Fusil à pompe semi-auto | Organes de visée (iron sights) — aucune optique détectée | 4 | 8.8 |
| AA-12 | Fusil à pompe full-auto | Organes de visée (iron sights) — aucune optique détectée | 8 | 5.8 |
| K3 | Mitrailleuse (LMG) | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.4 |
| Model (sans nom n°2) | Mitrailleuse (LMG) | Organes de visée (iron sights) — aucune optique détectée | 5 | 6.2 |
| PKM | Mitrailleuse (LMG) | Organes de visée (iron sights) — aucune optique détectée | 7 | 7.1 |
| Ultimax 100 | Mitrailleuse (LMG) | Organes de visée (iron sights) — aucune optique détectée | 6 | 7.3 |
| Panzerfaust 3 | Lance-roquette | Viseur optique de lance-roquette | 8 | 11.1 |

## 5. Plan proposé (découpé en parties)

| Partie | Contenu | État |
|---|---|---|
| **1** | Cette analyse | ✅ fait |
| **2** | Générateur commun dans l'installeur, 15 **types** de fonctionnement (stats + animations 1re/3e personne + viseur + sons repris de tes armes), mode **rafale** ajouté au WeaponController, **Regen Coil** refaite, et **1 gun par type** (≈ 15 guns) à tester dans Studio | prochaine étape |
| **3** | Les ≈ 113 autres guns, réglés d'après tes retours de la partie 2 | après tes tests |
| **4** | Munitions vérifiées par le serveur (optionnel, voir question) | à décider |
| **5** | Streak : 3 ou 4 guns au choix, débloqués à vie | plus tard (comme tu l'as dit) |

**Pourquoi 1 gun par type d'abord :** si l'orientation, la main ou la visée d'un type est fausse, je la corrige une seule fois pour tout le type. Je ne publie pas 128 armes à refaire.

**Installation :** comme d'habitude, un fichier `INSTALLERS_v113.rbxmx` et **une seule ligne** dans la barre de commande. L'installeur :
- se relance sans dupliquer ;
- crée un point Ctrl+Z ;
- protège chaque arme par un `pcall` ;
- affiche un journal `[OK]` / `[ERREUR]` et un résumé à la fin ;
- range les armes dans ServerStorage **sans les mettre en vente**.
