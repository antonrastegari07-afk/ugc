# 🗺️ v164 — MapSwap164 : changement de map PvP sans pic de lag

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.MapSwap164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.MapSwap164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.MapSwap164)("uninstall")` (ou Ctrl+Z).

**Créé :** ServerScriptService ▸ **MapStage164** (ModuleScript).
**Modifiés :** ServerScriptService ▸ « PVPMapManager » (2 lignes), StarterPlayerScripts ▸ « affichage nb kill sur 100 daily pvp » (2 retouches).

## Le problème (le lag toutes les 10 à 15 min)
- Toutes les **10 min 23 s** environ (10 min de manche, 20 s de vote, 3 s), le serveur change la map PvP.
- Il posait la nouvelle map **d'un coup**, en une seule image : Nuketown, c'est **9 816 objets**.
- Puis il **détruisait l'ancienne d'un coup**.
- Résultat : tous les joueurs du serveur, même ceux de l'obby, recevaient ces milliers d'objets au même moment. C'est le **gros freeze** que les joueurs remarquent.
- En plus, le panneau « kills daily PvP » **fouillait toute la map chaque seconde** sur chaque client.

## La correction
- **Map posée par petits paquets** : au plus 400 morceaux de décor par image, pendant environ 0,5 s.
  - Les **scripts, portes, objets avec soudures ou valeurs** arrivent seulement **à la dernière image, tous ensemble**.
  - Le jeu voit donc la map « complète d'un coup », comme avant. **Rien ne change dans le fonctionnement.**
  - Sur un test avec 11 060 objets, le pire moment passe de **11 060 objets d'un coup à 1 172**.
- **Ancienne map détruite par petits paquets** aussi.
- **Sécurités** :
  - seuls les morceaux 100 % ancrés, sans script et sans lien vers l'extérieur sont posés en avance ;
  - en cas d'erreur, tout est remis et la map est posée comme avant ;
  - si MapStage164 manque, l'ancienne ligne est utilisée.
- **Panneau kills** :
  - il ne cherche plus son texte que quand une map arrive ;
  - son compte à rebours ne tourne que pendant le reset. **Plus de boucle chaque seconde.**

## Testé
- Simulation avec le vrai Luau (`test/run.py installers/MapSwap164/MapStage164.new.lua`) : **14 sur 14**.
  - Ce qui est vérifié :
    - la map arrive intacte (chaque objet à sa bonne place) ;
    - les scripts arrivent à la dernière image ;
    - les morceaux non ancrés ou soudés ne sont jamais posés en avance ;
    - une erreur au milieu ne casse rien ;
    - la destruction se fait par paquets.
- Syntaxe et désinstallation OK. Les 40 ordres mélangés sont OK.
