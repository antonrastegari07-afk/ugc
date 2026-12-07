# v127 — Fixes127 : corrections des boutons PvP mobile

> ⚠️ **À installer APRÈS la v126.** Elle met à jour le script créé par la v126.
> Si tu n'as pas encore la v126, installe d'abord `INSTALLERS_v126`, puis la v127.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v127.Fixes127)("check")
require(game.ServerStorage.INSTALLERS_v127.Fixes127)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v127.Fixes127)("uninstall")` (ou Ctrl+Z). On revient alors exactement à la v126.
Si un jour tu veux tout enlever : désinstalle d'abord la v127, **puis** la v126.

## Script modifié et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** (créé par la v126) | Nouvelle version du script, en une seule modification réversible. | Toutes les corrections ci-dessous. |

Aucun autre script n'est touché. Il n'y a toujours **aucune boucle permanente**, rien ne fait gagner ou perdre des points, et rien n'est supprimé.

## Ce qui change

1. **Exit Arena plus haut** : juste sous la barre du haut, et au-dessus des boutons des armes.
   - **Pourquoi il était trop bas :** le script mesurait mal l'écran pour la ScreenGui du bouton Exit, qui ne prend pas en compte la barre Roblox. Le bouton se retrouvait donc décalé vers le bas.
   - **La correction :** toutes les positions sont maintenant mesurées depuis un repère « écran entier ». Après l'affichage, le script vérifie **une seule fois** que chaque bouton est bien à sa place, et le corrige si besoin (3 fois maximum, jamais en boucle).
   - Le bouton ne peut plus jamais passer sur la barre du haut, quelle que soit la taille de l'écran.
2. **Le bouton lock blanc (en bas à droite) est caché en PvP.**
   - Il s'agit de StarterGui ▸ ShiftLockButton.
   - Hors PvP, il revient exactement comme avant.
3. **Bouton VIEW même sans arme** : en PvP sans arme, un bouton VIEW apparaît à la même place. Il fait la même chose que la touche B sur PC. Avec une arme en main, c'est celui de l'arme qui s'affiche, comme avant.
4. **Anneau BLEU** (au lieu de jaune) sur les boutons activés : sprint, ADS.
5. **Munitions réparées** (le « 30 / 30 » doublé et barré).
   - **La cause :** le cadre des munitions de tes armes a le vieux style Roblox `RobloxRound`, qui dessine sa propre image par-dessus.
   - **La correction :** le script le passe en style normal et dessine une pilule propre, avec le texte au-dessus de la barre jaune.
6. **Éditeur (Settings ▸ PVP BUTTONS ▸ EDIT) refait au style Settings** (voir `icones/maquette127_editeur.png`).
   - Le panneau est noir, avec la police et les boutons 3D des Settings : **SAVE** (vert), **RESET** (gris), **CANCEL** (rouge).
   - Les boutons à placer sont **blancs et opaques**, avec leur **nom au-dessus** (Fire, Jump, Aim…). On voit tout de suite lequel est lequel.
   - Le bouton choisi a un **anneau bleu**, et son nom passe en bleu.
   - Le panneau se **cache pendant que tu glisses** un bouton, pour ne pas gêner, puis il revient.
   - Le reste de l'interface est caché pendant l'édition, et revient exactement comme avant ensuite.

## Réglages (en haut du script MobilePvPButtons)

- `DEFAULT.exit` : place de base du bouton Exit (`b = 150` = distance depuis le haut, en pixels de référence) et sa taille (`size = 1.3`).
- `DISC.OnStroke` : couleur de l'anneau des boutons activés (bleu).
