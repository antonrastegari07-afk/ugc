# Technique des installeurs — guide pour un autre chat Claude

> **À l'utilisateur :** au début d'un nouveau chat, écris simplement :
> « Lis `installers/TECHNIQUE_INSTALLEURS.md` et suis-le pour toutes mes demandes. »
> et envoie ton dernier fichier de jeu complet (`.rbxl`).

Ce document explique **exactement** comment les installeurs de ce dépôt sont fabriqués, testés et livrés.

---

## 1. Règles permanentes (demandées par l'utilisateur)

- **Langue :** répondre en **français simple**, avec un récap court à la fin de chaque livraison.
- **Format :** les installeurs sont des **ModuleScripts** dans un fichier `.rbxmx`, nommé `INSTALLERS_vXXX`. L'utilisateur le glisse dans `ServerStorage`, puis tape dans la barre de commande de Studio :
  - `require(game.ServerStorage.INSTALLERS_vXXX.<Id>)("check")` vérifie sans rien changer ;
  - `require(game.ServerStorage.INSTALLERS_vXXX.<Id>)()` installe ;
  - `require(game.ServerStorage.INSTALLERS_vXXX.<Id>)("uninstall")` retire.
- **Ce que chaque installeur doit garantir :**
  - expliquer **quels scripts il modifie et pourquoi** (dans le LISEZMOI et dans les commentaires du code) ;
  - **0 lag, 0 exploit, 0 gain ou perte de points involontaire, ne rien détruire** ;
  - **réversible** (`uninstall`) et **relançable sans doublon** ;
  - un point d'annulation **Ctrl+Z** (ChangeHistoryService), des messages `[OK]` / `[ERREUR]` dans la console ;
  - les chaînes longues `[=[ ]=]` pour le code injecté.
- **Une livraison = un nouveau nom + un nouveau numéro de version** : `Fixes152`, bundle `v152`, etc.
- **Pas de boucle permanente** (`while true`, `Heartbeat` qui tourne toujours) : tout passe par des **événements**.
- **Livrables :** un dossier `installers/<Id>/` avec `LISEZMOI.md`, le `.rbxmx` copié dans `installers/`, et un récap en français. Les fichiers sont envoyés à l'utilisateur.
- **Git :**
  - commit + push uniquement sur la branche de travail de la session ;
  - pas de pull request sauf si l'utilisateur la demande ;
  - aucun nom de modèle d'IA dans les commits.
- **Interdits :**
  - installer `PointsSafety` ;
  - tout texte en jeu qui renvoie hors de Roblox ;
  - réactiver les animations d'équipement des anciennes armes ;
  - le contour blanc sur les boutons d'arme pendant la visée.
- **Vue PvP mobile en 1re personne par défaut :** demandée par l'utilisateur en v152 (`FirstPerson152`).
  Pour revenir à l'ancien système : `MOBILE_FIRST_PERSON_DEFAULT = false` dans `WeaponSharedState`.
- **Pubs (v152, `HowToPlay152`) :** AdGui image seulement, panneaux de taille valide (8 × 4,5 à 32 × 18 studs)
  posés dans Studio, jamais derrière un mur ni sous l'interface, jamais aux joueurs inactifs (> 60 s)
  ni à ceux arrivés par reload AFK, `PolicyService.AreAdsAllowed` respecté, pas de pub en image de secours.
  Depuis v154 (`HowToPlay154`) : panneaux 16:9 (12 × 6,75), un seul effet de flou allumé à la fois
  + garde GPU (le flou de profondeur est coupé si les images/s baissent), aucun contour sur les boutons.
- **How to Play (v155, `HowToPlay155`) :** s'ouvre / se ferme comme Settings et Streak (monte de 6 % en
  0,3 s Back ; descend de 6 % en 0,22 s Quad In, via une copie sans scripts). Les panneaux pub lisent la
  position de la fenêtre à chaque image (seulement fenêtre ouverte ou en fermeture) : même mouvement.
  Vue et mouvements rendus dès le début de la fermeture.
- **How to Play (v156, `HowToPlay156`) :** sortie = la VRAIE fenêtre rapetisse jusqu'à 0 (son panneau
  intérieur est posé 0,24 s dans une coque, puis remis) ; panneaux pub glissent hors de l'écran vers leur
  côté. Panneaux tournés comme la référence (Tilt 8°, Roll 1,5°). Panneaux rangés SEULEMENT si AFK
  (demande de l'utilisateur : pas au changement de fenêtre, pas après 60 s). PolicyService gardé (flag).
- **Restriction PvP (v158, `PvPRestrict158`, remplace `PvPRestrict152`, mêmes données `PvPRestrict_v1`) :**
  paliers 15 min / 1 h / 24 h / 24 h puis ban PvP ; **1 palier en moins par semaine** sans nouvelle
  restriction (demande de l'utilisateur : pas de faux ban définitif) ; un ban déjà tombé reste jusqu'à
  `_G.PvPRestrict.Clear(userId)` (l'historique est gardé). Historique (15 sanctions) dans le profil admin,
  onglet ⚔️ PvP dans 🚨 A-CHEAT (OrderedDataStores `PvPRestrict_count` / `_last` / `_ban`, écrits seulement
  quand une sanction tombe). Un restreint qui entre dans la zone PvP (`Workspace ▸ SpeedZone`) est renvoyé
  à son checkpoint (`_G.SafeTeleport`). La notif « joined the 1v1 PVP » attend `InArena = true`.
- **How to Play (v159, `HowToPlay159`, d'après la vidéo de référence) :** SEULEMENT à la 1re ouverture de la
  partie (au join, < 180 s) : caméra reculée (38 studs, 22° vers le bas, place testée par Spherecast ; sinon
  autres angles / plus haut ; pas de place → pas de recul), panneaux POSÉS dans le décor devant elle, image
  nette. Fermeture : fenêtre 0,14 s, puis la caméra normale est rendue et mélangée depuis la place reculée
  (0,1 s de pause + 0,85 s Quart Out, pas lié juste après la caméra Roblox) ; les panneaux restent, rangés à la
  fin. Ouvertures suivantes : vue figée + flou, SANS recul et SANS panneaux. FOVOffset = 0 pour ce menu.
- **How to Play (v160, `HowToPlay160`) :** comme la 159, mais : une SEULE direction testée (derrière le joueur,
  axe de sa caméra) ; pas de place → comportement 156 (pas de recul, panneaux qui glissent). La caméra n'est
  JAMAIS mise en `Scriptable` : elle reste `Custom` et la vue est posée par-dessus (RenderStep Last+90) → rien à
  rendre à la fermeture, aucune caméra figée possible. Filet à chaque image (fenêtre plus à l'écran → fermeture).
  Vol : 0,1 s + 1,4 s, vitesse 20·t·(1−t)³ (position 1 − (1−t)⁴·(1+4t)). Flou de profondeur : 1 stud net
  autour des panneaux (avant 3), intensité 1.
- **How to Play (v161, `HowToPlay161`) :** le jeu est en **StreamingEnabled** → le modèle des panneaux peut
  arriver après l'ouverture : son arrivée (workspace.ChildAdded / model.ChildAdded) relance le placement.
  Pièces invisibles (Transparency ≥ 0,9) ignorées pour la visibilité des pubs ; panneau caché → essai 25 % plus
  grand. Recul : même axe, 22° → 30° → 38° (limite, diagonale). Flou de profondeur aussi en recul, 0,8 stud net.
  Vol 1,1 s. Essais de vue : 40 × 0,3 s puis 1,5 s tant que la fenêtre est ouverte.
- **How to Play (v162, `HowToPlay162`) :** vue restreinte → panneau caché par des murs : comme « Invisicam »,
  les pièces qui le cachent passent à `LocalTransparencyModifier = 1` (client seulement, collisions intactes)
  tant qu'il est là, remises à `park()`. Jamais un sol (touché par le dessus) ; terrain, sol devant le centre
  ou > 40 pièces → pas de panneau.
- **Lag (v163, `Perf163`) :** « apparition part obby » relisait TOUTE la map toutes les 2 s chez chaque joueur
  (même défaut que NpcDialog_Client en v152). Maintenant : une lecture au départ, puis événements
  (`workspace.DescendantAdded` pour les zones, `zone.ChildAdded`, `model.DescendantAdded` pour les pièces streamées,
  `AncestryChanged` pour oublier un model sorti). Transparence / taille d'origine gardées par pièce (tables faibles)
  → une pièce qui revient après le streaming réapparaît bien. Testé en simulation : 0 scan en 100 s (avant 49).
- **Lag (v164, `MapSwap164`) :** le changement de map PvP (toutes les ~10 min 23 s) posait jusqu'à 9 816 objets
  en UNE image puis détruisait l'ancienne map en une image → gros freeze chez tous. `MapStage164.place` pose le décor
  sûr (profondeur > 1, tout ancré, sans script, sans lien externe, hors model Atomic/Persistent) par paquets de 400
  via `ServerStorage.MapStage164_Park`, le reste (scripts, portes…) arrive en une fois à la dernière image.
- **Lag (v164, `LagClient164`) :** `Points` change CHAQUE seconde (time.lua) → ne jamais réagir à
  `player.AttributeChanged` sans filtrer le nom de l'attribut (CustomBackpack reconstruisait le sac chaque seconde).
- **Scripts désactivés :** `live_client.txt` (scratchpad) ne tient pas compte de `Disabled`. Pour savoir si un script
  tourne vraiment, lire `Disabled` / `RunContext` dans le `.rbxl` (RunContext 2 = client, 1 = serveur, 0 = selon le parent).
  Ex. : le LocalScript « test » (espion caméra) est `Disabled = true` ; « test new chcekpoint effects » est actif.
- **Tests v164 :** simulations Luau dans `installers/<Id>/test/` (`python3 installers/<Id>/test/run.py <source>`) +
  un test de combinaison (les 9 installeurs posés et retirés dans 40 ordres au hasard → fichiers identiques à l'origine).
- **Lag mobile (v167, `LBStream167`) :** streaming `Opportunistic` (rayon 350) → une pièce qui sort puis revient est
  une NOUVELLE instance. Tout ce qui est construit « par pièce » (copie SurfaceGui des leaderboards dans le PlayerGui,
  ~4 000 éléments par board) doit être RANGÉ (Enabled=false, Adornee=nil) puis rebranché par nom, jamais détruit/reconstruit.
  Tables indexées par des pièces streamées → clés faibles (`__mode = "k"`). Animations : sauter celles dont le
  LayerCollector est éteint. Le PC absorbe ces pics, le mobile non (et le mobile streame plus souvent : moins de mémoire).
- **Noms des fichiers de l'extraction :** `re.sub(r'[^A-Za-z0-9_./ -]','_',chemin)` (+ `__N` pour les doublons, voir `_INDEX.tsv`).
- **Règle anti-lag :** jamais de `workspace:GetDescendants()` dans une boucle ou un Heartbeat. Une lecture au
  démarrage + `DescendantAdded` / `ChildAdded`, ou `CollectionService:GetTagged`.
- **Statut AFK (v154, `PlayerCount154`) :** une seule source de vérité = attribut `IdleAFK` du joueur
  (posé par le SERVEUR). AFK = 2 min sans VRAIE action (touche, clic, doigt, molette, bouton manette,
  stick > 0,6, souris ≥ 30 px), ou arrivé par un téléport vers ce jeu (reload AFK) tant qu'il n'a rien
  touché (« AFK jusqu'à preuve du contraire »). Le focus de la fenêtre, les micro-mouvements, un stick
  qui dérive et les capteurs ne comptent pas. Aucun message client n'est jeté (le dernier est appliqué
  après l'anti-spam). Tout script qui a besoin de savoir si un joueur est AFK lit `IdleAFK`.
- **À garder :** le `SnapRadius` du tir automatique reste réduit (0.70).
- **Confidentialité :** l'email de l'utilisateur est privé.
- **Questions :** l'utilisateur préfère des **questions à choix multiples** (fenêtres de question), qu'il peut cocher pendant le travail.
- **Docs Roblox :** create.roblox.com et le DevForum sont bloqués par le réseau, mais la doc officielle se lit sur
  `raw.githubusercontent.com/Roblox/creator-docs/main/content/en-us/<chemin>.md`.

---

## 2. Les outils (dans `installers/tools/`)

| Fichier | Rôle |
|---|---|
| `rbxl.py` | Extrait **tous les scripts** d'un `.rbxl` binaire en fichiers `.lua` (+ `_INDEX.tsv`, `_TREE.tsv`) |
| `texts.py` | Affiche tous les `Text` des objets sous un chemin (pour lire les prix et labels en jeu) |
| `attrs.py` | Lit les attributs (utilisé par `prices.py`) |
| `prices.py` | Liste les TextLabels qui ont l'attribut `LivePriceId` (prix affichés en jeu) |
| `luau/get.sh` | Télécharge le **vrai compilateur Luau** (une fois). `build.sh` l'utilise alors en priorité |
| `luau/check.sh` | Syntaxe vérifiée par `luau-compile` : lit **tout** le Luau (types, if-expressions…) |
| `luau/globals.py` | Comme `globals.js`, avec `luau-analyze` : bloque toute nouvelle globale inconnue |
| `lp/check.js` | Vérifie la **syntaxe Luau** d'un fichier (via luaparse + pré-traitement) — de secours, ne lit pas les types Luau |
| `lp/globals.js` | Signale toute **nouvelle variable globale** ajoutée par un patch (typo = bug) |
| `../build.py` | Applique, teste, vérifie la désinstallation et **fabrique le `.rbxmx`** |
| `build.sh` | Lance `build.py` avec les deux vérificateurs |
| `exemple_mk151.py` | Exemple réel de **générateur** d'installeur (v151) |
| `../core/_Core.lua` | Le **moteur** qui tourne dans Studio (copié dans chaque `.rbxmx`) |

**Installation, une seule fois :**
```bash
pip install lz4 zstandard
bash installers/tools/luau/get.sh
cd installers/tools/lp && npm install
```

---

## 3. Étape 1 — extraire le jeu actuel

L'utilisateur envoie son `.rbxl`. On l'extrait **dans un dossier à part** (le scratchpad, jamais le dépôt) :
```bash
python3 -I installers/tools/rbxl.py <jeu.rbxl> <scratch>/extractedNN
```
Ensuite :
- lire `_INDEX.tsv` pour trouver les scripts (`grep -rn` dans le dossier) ;
- **comparer** le script réel avec la sortie du dernier installeur. Si ce n'est pas identique, l'utilisateur a modifié le jeu, et on part de **sa** version.

Pour lire des textes ou prix affichés en jeu :
```bash
python3 -I installers/tools/texts.py <jeu.rbxl> "StarterGui/PointsShop"
```
⚠️ Les prix des boutons peuvent être remplacés en jeu par le vrai prix Roblox (LivePrices). La source fiable est `ReplicatedStorage/ProductCatalog`.

---

## 4. Étape 2 — le principe du patch (find / replace)

Un installeur **ne réécrit jamais un script entier**. Il fait des remplacements précis :
- chaque modification = un fichier `<Nom>.find.lua` (texte exact à trouver) + `<Nom>.replace.lua` (nouveau texte) ;
- le texte `find` doit apparaître **exactement 1 fois** dans le script. Sinon tout s'arrête et **rien n'est modifié** (tout ou rien) ;
- le texte `replace` contient toujours le **marqueur** de l'installeur, par exemple `-- [Fixes152]`. C'est ce qui permet de savoir s'il est déjà installé ;
- **désinstaller** = appliquer les remplacements à l'envers, dans l'ordre inverse. `build.py` vérifie que ça redonne le script d'origine **octet pour octet**.

Le moteur `_Core.lua`, dans Studio :
1. trouve chaque script par son chemin (`{"ReplicatedStorage","WeaponSystem","WeaponController"}`) et refuse s'il y a 2 objets du même nom ;
2. prépare **toutes** les modifications en mémoire. Un seul problème = rien n'est touché ;
3. copie chaque script d'origine dans `ServerStorage ▸ BACKUP_<Id>_v<version>` ;
4. écrit les nouveaux scripts (`ScriptEditorService:UpdateSourceAsync`) entre deux points ChangeHistory (Ctrl+Z possible) ;
5. affiche `[OK]` / `[ERREUR]` avec la liste de ce qui a changé.

Un manifest peut aussi :
- **créer** de nouveaux scripts (`"creates"`) ;
- lancer une étape spéciale (`"hook"` : un module Lua avec `precheck` / `prepare` / `apply`), par exemple pour créer des objets ou de l'UI.

---

## 5. Étape 3 — écrire un générateur `mkNNN.py`

On ne tape pas les fichiers find / replace à la main. On écrit un petit script Python (voir `tools/exemple_mk151.py`) :

```python
import json
S='<scratch>'; I='<repo>/installers'; OUT=I+'/Fixes152'
src=open(S+'/installer_test/Fixes151__ReplicatedStorage_WeaponSystem_WeaponController.lua').read()
def W(i,f,r,s=None):            # i = nom de l'edit, f = find, r = replace, s = autre script
    t = src if s is None else s
    assert t.count(f)==1,(i,t.count(f))   # le repère doit être UNIQUE
    open(f'{OUT}/{i}.find.lua','w').write(f); open(f'{OUT}/{i}.replace.lua','w').write(r)

W('N1', '''texte exact existant\n''', '''texte exact existant\n-- [Fixes152] explication en français\ncode ajouté\n''')
...
m={"id":"Fixes152","title":"... (à installer APRÈS la v151) : ...","version":1,"marker":"[Fixes152]",
   "testroot":S+"/extractedNN","bundle":"v152","baseline":[...],
   "targets":[{"path":["ReplicatedStorage","WeaponSystem","WeaponController"],"class":"ModuleScript","edits":["N1",...]}],
   "creates":[]}
json.dump(m,open(OUT+'/manifest.json','w'),ensure_ascii=False,indent=1)
```

**Points importants :**
- **Partir du bon texte.** Si un script a déjà été modifié par des installeurs précédents qui ne sont pas encore dans le `.rbxl`, on part du résultat du build précédent (`installer_test/<IdPrécédent>__<chemin>.lua`). On décrit cette chaîne dans `"baseline"` : la liste des `{path, folder, edits}` déjà appliqués avant, dans l'ordre. `build.py` les rejoue pour retrouver l'état de départ.
- `"testroot"` = le dossier extrait à utiliser pour ce test.
- **Choisir des repères courts mais uniques** (1–3 lignes). Ne jamais prendre un repère que l'installeur lui-même modifie à un autre endroit.
- **Commenter en français** dans le code ajouté : `-- [Fixes152] pourquoi`.
- **Ne jamais ajouter de variable globale** : toujours `local`, ou un champ d'une table existante. `globals.js` bloque sinon.
- Le serveur décide de tout ce qui touche aux points, aux achats et aux récompenses. On ne fait jamais confiance au client.

---

## 6. Étape 4 — construire et tester

```bash
bash installers/tools/build.sh <scratch>/extractedNN Fixes152
```
Il faut voir, pour chaque script :
```
✅ ReplicatedStorage > WeaponSystem > WeaponController: 15 edits, syntax OK, uninstall OK
📦 .../installer_test/INSTALLERS_v152.rbxmx
```
- `syntax OK` = le Luau du résultat est valide ;
- `uninstall OK` = la désinstallation redonne l'original exact ;
- **aucune nouvelle globale** (sinon `NEW GLOBALS: ...` et échec).

Un build partiel (avec un Id) écrit dans le dossier de test. On **copie ensuite** le `.rbxmx` dans `installers/` :
```bash
cp $TMPDIR/installer_test/INSTALLERS_v152.rbxmx installers/
```
Relire aussi le script final (`installer_test/Fixes152__....lua`) autour de chaque modification, pour vérifier la logique et pas seulement la syntaxe.

---

## 7. Étape 5 — livrer

1. `installers/Fixes152/LISEZMOI.md` en français simple :
   - quoi installer et dans quel ordre (« à installer APRÈS la v151 ») ;
   - les 3 commandes (`check`, installer, `uninstall`) ;
   - **chaque script modifié et pourquoi** ;
   - ce qui a été vérifié (syntaxe, désinstallation, pas de boucle, pas d'exploit, pas de gain de points) ;
   - comment tester en jeu.
2. Commit + push sur la branche de travail (réessayer le push jusqu'à 4 fois si le réseau coupe).
3. Envoyer à l'utilisateur le `.rbxmx` et le `LISEZMOI.md`.
4. Récap court en français : ce qui a changé, ce qui a été vérifié, quoi tester.

---

## 8. Pièges déjà rencontrés

- **Utiliser une fonction avant sa définition** dans un script Luau : elle vaut `nil`. Il faut la passer par une table (par exemple `Extra.stopVM = StopViewmodel` au moment de l'équipement).
- **Personnage mort gardé en mémoire** (`PlayerCharacterDestroyBehavior` = Default) : l'ancienne arme peut continuer à écouter. Il faut la débrancher à `CharacterRemoving`.
- **`SignalBehavior` = Deferred** : les événements arrivent un peu plus tard. Ne pas supposer un ordre immédiat.
- **Prix affichés ≠ prix réels** : les labels du fichier sont des valeurs de secours. Lire `ProductCatalog`.
- **Le jeu de l'utilisateur change entre deux livraisons** : toujours ré-extraire son dernier `.rbxl` et comparer avant de patcher.
- Le réseau du conteneur bloque les API Roblox (`apis.roblox.com`, `economy.roblox.com`) : ne pas compter dessus.

## Notes v168
- **HUD du haut (HudTop168)** : HudLayoutClient et les boutons du haut se parlent par attributs posés sur `TopBarGui`.
  - `HudCompact` (0 / 1 / 2) est demandé par HudLayoutClient.
  - `HudCompactApplied` est la réponse du script des boutons, après `place()`.
  - `HudCompactReady` veut dire que le script des boutons sait faire le compactage.
  - Le niveau revient à 0 à chaque changement de taille d'écran.
  - Simulation : `python3 installers/HudTop168/test/run.py`. Pour le mock de `GuiService.TopbarInset`, il faut un `typeof` qui renvoie `"Rect"` : sinon le script prend la largeur de repli (120).
- **Réglages d'objets du Workspace (StageLag168)** : l'ancienne valeur est gardée dans un attribut au nom de l'installeur, sur chaque objet. `prepare` compte les objets marqués et `revert` remet la valeur.
- **Positions des pièces** : `props.py` ne lit pas les CFrame. Le petit lecteur `scratchpad/lag168/cf.py` lit le type 0x10 pour trouver ce qu'il y a autour d'un checkpoint.

## Notes v169
- AdminText169 : le vrai nom du script est « ADMIN ABUSE — CLIENT » (tiret long) ; le fichier extrait s'appelle « ADMIN ABUSE _ CLIENT.lua ».
- Bannière : la largeur de chaque barre est dans `b.w` ; Ban.layout l'utilise si elle existe.
- Admin client `textRow` : quand maxLen > 40, la case passe en TextWrapped et ajuste sa hauteur (de 44 à 240 px) quand le texte change.
- AdminText170 remplace AdminText169 : le hook refuse tant que [AdminText169] est présent. Le serveur ajoute `byVerified` dans fireBanner (UserService + cache si l'expéditeur n'est pas là). Fond : UIGradient de transparence (fondu des 2 côtés, sans contour).
