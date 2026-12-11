# 🖐️ v164 — SensDevice164 : sensibilités séparées par appareil (PC / mobile / console)

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.SensDevice164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.SensDevice164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.SensDevice164)("uninstall")` (ou Ctrl+Z).

**Modifiés :** StarterPlayerScripts ▸ SettingsUI (3 retouches), ServerScriptService ▸ time (6 réglages enregistrés).

## Ce qui change
- Les 2 sensibilités, **Camera Sensitivity** et **Aim Sensitivity**, sont mémorisées **pour chaque appareil** : PC, mobile et console.
- **1re fois sur un nouvel appareil** : il reprend la sensi actuelle, celle du dernier appareil utilisé.
- **Ensuite**, chaque appareil garde **sa propre** sensi. Si tu la changes sur mobile, la sensi PC ne bouge pas.
- L'appareil est détecté de la même façon que pour la vue PvP par appareil (déjà dans le jeu), donc les deux restent cohérents.
- **Sécurité** :
  - si la sauvegarde n'est pas encore reçue, rien n'est écrit, pour ne jamais écraser une vraie valeur ;
  - « Cancel » dans le panneau remet aussi la sensi de l'appareil ;
  - aucun envoi au serveur si rien n'a changé.

## Testé
- Simulation avec le **vrai code patché** de SettingsUI (`test/run.py <SettingsUI d'origine>`) : **13 sur 13**.
  - Parcours testé : ancien joueur sur PC, puis mobile 1re fois, modification sur mobile, retour PC, retour mobile, Cancel, console 1re fois.
  - Aussi testé : la sauvegarde non reçue, et un chargement sans changement (0 envoi).
- Syntaxe et désinstallation OK. Les 40 ordres mélangés avec les autres installeurs sont OK.
