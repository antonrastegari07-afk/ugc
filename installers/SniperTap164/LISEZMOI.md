# 🔭 v164 — SniperTap164 : option « Sniper: Tap to Aim » (mobile)

## Installation
```lua
require(game.ServerStorage.INSTALLERS_v164.SniperTap164)("check")
```
```lua
require(game.ServerStorage.INSTALLERS_v164.SniperTap164)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v164.SniperTap164)("uninstall")` (ou Ctrl+Z).

**Modifiés :** WeaponController (1 ligne), SettingsConfig (1 option), ServerScriptService ▸ time (1 réglage enregistré).

## Ce qui change
- Une nouvelle option apparaît dans **Settings ▸ Combat ▸ AIM HELP** : **« Sniper: Tap to Aim »**.
  - Elle n'apparaît que sur mobile. Elle est **désactivée par défaut**, donc rien ne change pour ceux qui ne la touchent pas.
- **Option activée** : le bouton Aim du sniper marche comme pour les autres armes.
  - Un appui entre dans la lunette, un autre appui en sort.
  - Le bouton de tir reste visible et c'est lui qui tire.
  - Plus de tir au relâchement.
- L'option est enregistrée par le serveur, comme les autres réglages.

## Testé
- Syntaxe et désinstallation OK.
- Marche avec AimAssist164 et SensDevice164 : ils retouchent les mêmes scripts, mais à des endroits différents. Les 40 ordres mélangés sont OK.
