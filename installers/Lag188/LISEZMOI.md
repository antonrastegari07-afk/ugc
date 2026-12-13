# ⚡ v188 — Lag188 : les leaderboards ne se construisent plus en rafale

## Installation (dans Studio, sur une COPIE d'abord)
```lua
require(game.ServerStorage.INSTALLERS_v188.Lag188)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v188.Lag188)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v188.Lag188)("uninstall")` (ou Ctrl+Z).
⚠️ Il faut la v185 (JoinLag185) déjà installée : il modifie le code de lignes par pages qu'elle a ajouté.

## 🔍 Ce que la sonde après v187 a montré
- Le « UGCshop +119 » toutes les 6 s a disparu ✅
- Mais 4 leaderboards (Rebirth, Points, Donation, Streak) construisaient d'un coup les **88 lignes restantes**
  (~4 500 éléments chacun, en 3-4 secondes), entre 33 s et 60 s.

## 🧠 Pourquoi (déduit du code, pas vu en direct)
Depuis la v185, un board construit ~12 lignes, puis une page de plus quand la liste arrive presque en bas.
Quand un board sort du streaming (tu t'éloignes), il est « rangé » : éteint, sans pièce.
Sa mise en page ne se met plus à jour, donc la liste semblait toujours « presque en bas »
→ une page, puis une autre, puis une autre… jusqu'aux 100 lignes.

## ⚡ Ce qui change (ReplicatedStorage > LeaderboardCore)
- Un board éteint ou rangé ne construit plus de lignes en plus (les lignes déjà là sont juste mises à jour).
- Une nouvelle page attend que la page d'avant ait vraiment agrandi la liste. Sinon elle attend ton prochain scroll.
- Rien ne change quand tu regardes un board : scroll, FIND ME et FRIENDS marchent pareil.

## 🔬 Mesure
Relance la sonde JoinLagProbe185 en te promenant un peu sur la map (comme cette fois).
Les « LB_… 1248 » plusieurs secondes de suite devraient disparaître.
