# 🎅 v172 — SantaQuest172 : les quêtes de Santa

Même système que les quêtes de Jack à Halloween, en version Noël. On parle à Santa et il propose 2 quêtes, l'une après l'autre.

| Quête | Ce que tu fais | Récompense |
|---|---|---|
| 🎁 **Santa's Sack** | Santa te prête **sa hotte, sur ton dos**. Tu ramasses les cadeaux qui brillent autour de lui, puis tu viens vider la hotte à côté de lui (**Give Gifts**). Il faut 300 cadeaux, 30 par voyage, donc 10 allers-retours. | **1 500 Christmas Coins** |
| 🦌 **The Lost Reindeer** | Retrouve les **6 rennes** cachés dans la map. Chacun saute et s'envole vers Santa. | **2 500 Christmas Coins** + **cinématique** : le grand sapin s'illumine (guirlandes en spirale, étoile, feux d'artifice) et reste allumé chez toi |

Les coins arrivent dans le pass de Noël. La quête apparaît aussi dans l'onglet **Quests** du pass.

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v172.SantaQuest172)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v172.SantaQuest172)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v172.SantaQuest172)("uninstall")` (ou Ctrl+Z).
Ensuite : **publie le jeu**.

### Créé
Dans ServerScriptService ▸ **SantaQuest** :

| Script | Type | Rôle |
|---|---|---|
| `SANTA_CONFIG` | ModuleScript | Textes, récompenses, réglages |
| `SantaQuest_Server` | Script | Le cerveau : il vérifie tout et verse les coins |
| `SantaQuest_Client` | LocalScript | Copié chez les joueurs : rennes, cadeaux, plaque de la hotte |
| `SantaCinematics` | ModuleScript | La scène du sapin |

Dans Workspace ▸ **SantaQuest_ReindeerSpots** : 6 repères verts (`Reindeer1` à `Reindeer6`), 3 autour de chaque Santa.

### Modifié
- **NPC_DIALOG_CONFIG** : la chaîne `Santa` est branchée (`C.Chains.Santa`, `Chain = "Santa"`).
- **NpcDialog_Client** : la cinématique de fin prend le module de Santa (et non celui de Jack) quand on parle à Santa.

## ⚠️ À faire après l'installation
1. **Déplace les 6 repères verts** dans tes cachettes (Workspace ▸ SantaQuest_ReindeerSpots).
   - Le renne se pose dessus, tourné comme le repère.
   - Les joueurs ne voient jamais les repères : le serveur les range au démarrage.
2. **Tes modèles** (facultatif). Sans eux, des modèles simples sont dessinés en jeu.
   - **Rennes** : un Model `Reindeer` dans ServerScriptService ▸ SantaQuest ▸ **Assets** (crée le Folder `Assets`). La tête vers l'avant (-Z).
   - **Cadeaux** : un Folder `Gifts` dans ce même Assets, avec un ou plusieurs Models de cadeaux. Les parts qui ont l'attribut `Tint` prennent une couleur au hasard.
   - **Hotte** : c'est déjà le **SANTA bag** de ServerStorage ▸ Santa (ancien). Réglages dans SANTA_CONFIG ▸ Settings : `SackHeight`, et si besoin `SackOffset` / `SackRotation` (Vector3).
3. **Le sapin** : par défaut, le grand sapin le plus proche de Santa (`Christmas_Tree_047`). Pour en imposer un autre, mets-lui le **tag `SantaTree`** (Tag Editor de Studio).

## 🔒 Sécurité
- Le joueur ne déclare rien. Le serveur vérifie la distance réelle, la vitesse (anti-téléport), la quête active et si la hotte est pleine.
- Rendu de quête :
  - il est d'abord **réservé** dans le DataStore (`SantaQuest_v1`), puis les coins sont versés ;
  - c'est impossible deux fois, même en changeant de serveur ;
  - `_G.ChristmasEvent.SantaCoins` ne paie aussi qu'une fois par quête.
- Si le pass n'a pas pu verser les coins (pas encore chargé…), ils restent **dus** et sont versés à la prochaine connexion.
- Lecture DataStore ratée : les quêtes sont **gelées**, jamais remises à zéro.
- Les quêtes n'existent que **pendant le pass de Noël** (CHRISTMAS_EVENT_CONFIG ▸ StartUTC → EndUTC).
  - Avant 11 h, Santa dit de revenir.
  - À 11 h pile, tout s'ouvre tout seul, sans redémarrer.

## 💤 Lag
- **Aucune boucle permanente.**
- La surveillance anti-téléport ne tourne que si quelqu'un a une quête en cours, puis s'arrête.
- La sauvegarde se fait sur un retard unique, seulement quand il y a quelque chose à écrire.
- Chez le joueur, l'animation ne tourne que s'il y a des rennes, des cadeaux ou une hotte à afficher. La demande d'état au serveur ne se fait que pendant une quête.
- Les rennes loin de toi (plus de 260 studs) ne bougent plus et leurs effets sont coupés.

## 🧪 Tester dans Studio
- Chaque Play repart de zéro : le vrai DataStore n'est jamais touché.
- Pour recommencer sans relancer, dans la Command Bar (vue Server) :
  ```lua
  _G.SantaReset()
  ```
- Avant 11 h, les quêtes restent fermées dans Studio aussi, sauf si tu actives CHRISTMAS_EVENT_CONFIG ▸ `TestMode` (`Enabled` et `IgnoreDates` à true).
