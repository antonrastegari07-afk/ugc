# ⚡ v185 — JoinLag185 : arrivée moins laggy + board « LIVE UGC REDEEMS » réparé

## Installation (dans Studio, sur une COPIE d'abord)
```lua
require(game.ServerStorage.INSTALLERS_v185.JoinLag185)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v185.JoinLag185)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v185.JoinLag185)("uninstall")` (ou Ctrl+Z).
Indépendant de v184 (pas les mêmes scripts) : l'ordre d'installation ne compte pas.

## 🔍 Ce que la sonde 184 a montré
~87 000 éléments d'interface créés en 60 s. Les paquets de ~5 200 = **un leaderboard** :
LeaderboardCore construisait les **100 lignes d'un coup** (~50 éléments par ligne), et il y a
12 boards (points, kills, streak, rebirth, donations). Les paquets de ~2 300 = le board de donations (50 lignes).
La sonde comptait aussi les interfaces admin (AdminTools…), qu'un joueur normal ne reçoit pas.

## ⚡ Leaderboards (ReplicatedStorage > LeaderboardCore)
- Seulement les lignes **visibles + une marge** sont construites (~15 au lieu de 100 par board).
- La suite se construit **quand tu scrolles vers le bas**, une page à la fois. Les lignes déjà construites sont réutilisées.
- **FIND ME** marche toujours : ta ligne est construite au besoin, puis la liste scrolle dessus.
- Vaut aussi pour le classement du menu de donations.

## 🟣 Board LIVE UGC REDEEMS (UGCLiveFeedClient / UGCLiveFeedServer)
- **Lag** : lignes construites par pages comme les leaderboards (~12 au lieu de 50 par board), 2 éléments inutiles en moins par ligne.
- **Scroll** : barre plus épaisse, flèches ▲ ▼ à droite (tactile + souris), et la molette fait défiler la liste quand la souris vise le panneau (sans zoomer la caméra).
- **Achats « manquants »** : on ne voyait que les ~6 premières lignes puisque le scroll ne marchait pas. Le board garde les 50 derniers redeems (tous serveurs). Normal : un même joueur qui reprend le même UGC dans les 5 min n'apparaît qu'une fois (anti-doublon du log).
- **Ordre** : l'heure du redeem est prise avant de chercher le nom du joueur (si le joueur était parti, la recherche pouvait prendre quelques secondes et le redeem était classé trop tard).

## 🔬 Nouvelle sonde : JoinLagProbe185 (admins seulement)
Même mesure que la 184, mais elle dit **quelle interface** crée les éléments (ex. `LB_PointsLeaderboard`),
marque les interfaces `[admin]` et donne le top 15 à la fin. Elle coupe la sonde 184 si elle est encore là.
Rejoue en Studio ET en vrai serveur, puis envoie-moi la console (F9).
