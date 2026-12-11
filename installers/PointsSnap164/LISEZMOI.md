# 📸 v164 — PointsSnap164 : photo quotidienne des points (≥ 200 000), gardée 1 mois

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.PointsSnap164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.PointsSnap164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.PointsSnap164)("uninstall")` (ou Ctrl+Z). Les photos déjà prises restent dans le DataStore, rien n'est effacé.

**Créé :** ServerScriptService ▸ **PointsSnap164** (Script).
**Modifiés :** ServerScriptService ▸ Admin server (1 lecture en plus), ServerStorage ▸ AdminClientScripts. ▸ Admin client (1 carte en plus).

## Ce qui change
- **Une photo par jour et par joueur**, seulement s'il a **au moins 200 000 points**.
  - La photo est prise 25 s après le chargement de sa sauvegarde.
  - Elle note la date, les points, les Robux dépensés et le nombre de rebirths.
- **Optimisé pour 60 000 joueurs par jour** :
  - au plus **1 lecture et 1 écriture** par joueur et par jour, et seulement pour les joueurs à 200 000 points ou plus ;
  - pas de nouvelle photo si l'un de ces deux cas est vrai :
    - la photo du jour existe déjà ;
    - les points sont identiques à une photo de moins de 7 jours. Un joueur qui ne bouge pas ne crée pas de photos inutiles.
  - aucune boucle par joueur et aucun envoi au client.
- **Supprimée 1 mois après, jour pour jour.**
  - Exemples : une photo du 11 mars part le 11 avril ; une photo du 31 janvier part le 3 mars, car février n'a pas de 31.
  - Chaque photo trop vieille est retirée quand le joueur revient.
  - Pour ceux qui ne reviennent pas, **un seul serveur à la fois** fait le ménage, toutes les 6 h, par petits paquets lents et en respectant le budget DataStore de Roblox.
  - Ce ménage ne tourne pas dans Studio.
- **Panneau admin** : la fiche d'un joueur a une nouvelle carte **« 📸 POINTS HISTORY »**.
  - On y voit chaque jour et l'écart avec le jour d'avant.
  - **Une baisse est en rouge** : on repère tout de suite un problème.
- **Lecture seule** : ce script **ne change jamais les points**.

## Testé
- Simulation avec le vrai Luau (`test/run.py installers/PointsSnap164/PointsSnap164.new.lua`) : **19 sur 19**.
  - Ce qui est vérifié : le seuil de 200 000, une seule photo par jour, les points inchangés (moins de 7 jours ou plus), l'expiration jour pour jour (y compris fin de mois), la fiche admin, le ménage avec un seul serveur (et la reprise si ce serveur s'arrête), un joueur qui part avant les 25 s.
- Syntaxe et désinstallation OK. Les 40 ordres mélangés sont OK.
