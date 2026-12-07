# v137 — Fixes137 : Exit Arena visible, arme en main dès le respawn, bouton slide → saut, Settings tout en haut

> ✅ **À installer APRÈS la v136** (ordre : … → v135 → v136 → v137).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v137.Fixes137)("check")
require(game.ServerStorage.INSTALLERS_v137.Fixes137)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v137.Fixes137)("uninstall")` (ou Ctrl+Z). Tout revient comme en v136.
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

Ces changements ne touchent à rien d'autre : pas de points gagnés ou perdus, pas d'achat, aucune boucle, rien de nouveau côté serveur.

## 1. Exit Arena reste affiché pendant l'écran de mort

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** | Z2 : `ExitArenaGui` est retiré de la liste des interfaces cachées à la mort. Les autres boutons PvP restent cachés. |

## 2. Respawn : l'arme est déjà en main

**Avant :** le perso réapparaissait, puis 0,3 s plus tard l'arme sortait avec son animation. Ça faisait bizarre.
**Maintenant :** l'arme est mise en main **dès qu'elle est prête**, une ou deux images après la réapparition. Il n'y a **pas d'animation de sortie** : elle est déjà en main, comme si elle n'était jamais partie.

Pourquoi le client et pas le serveur ? Si le serveur mettait l'arme en main avant que ses scripts aient démarré, ils ne recevraient jamais « Equipped ». Les bras ne seraient pas soudés à l'arme, il n'y aurait pas de sons, et l'arme ne tirerait pas. Le client attend donc le signal « arme prête », puis l'équipe tout de suite.

| Script | Modif |
|---|---|
| WeaponSystem ▸ **WeaponController** | ZC : quand une arme est prête (ses scripts écoutent « Equipped »), elle reçoit l'attribut **local** `WCReady`. |
| StarterPlayerScripts ▸ **PvPRespawnHelper** | ZE, ZH : plus d'attente de 0,3 s. L'arme de ta mort est mise en main dès qu'elle est prête. Si elle n'arrive pas dans les 0,5 s, c'est la 1re arme de l'inventaire. |
| WeaponSystem ▸ **GunAnimator** | ZD : si l'arme vient d'être mise en main au respawn (attribut local `SpawnEquipAt`), l'animation de sortie n'est pas jouée. |

## 3. Pendant un slide, le bouton SLIDE devient un bouton SAUT

- Pendant la glissade, le bouton slide prend **l'icône du saut**.
- Si tu appuies dessus, ça **annule le slide et saute**, exactement comme un saut normal. Garder le doigt appuyé fait sauter en continu, comme le bouton saut.
- Quand tu relâches, aucune nouvelle glissade ne part. L'icône redevient « slide » à la fin du slide.
- En plus, le **bouton SAUT PvP** annule maintenant le slide comme le saut de Roblox. Avant, il ne passait pas par l'annulation.

| Script | Modif |
|---|---|
| WeaponSystem ▸ **WeaponMechanics** | Z7 à ZA : le bouton slide devient un saut pendant le slide (attribut `SlideJump` sur le bouton pendant qu'on le tient). ZB : une seule fonction « un saut annule le slide », utilisée aussi par le bouton saut PvP. |
| WeaponSystem ▸ **WeaponSharedState** | Z6 : signal `JumpPressed` (le bouton saut PvP prévient la mécanique). |
| StarterPlayerScripts ▸ **MobilePvPButtons** | Z3 : le saut PvP envoie ce signal. Z4, Z5 : l'icône du bouton slide passe à « saut » pendant le slide (attribut `WeaponSliding`) et tant qu'on tient ce saut. |

## 4. Settings sur mobile : vraiment tout en haut

**Pourquoi tu ne voyais pas de changement :** la v136 ne montait le panneau que si Roblox confirmait que la barre du haut était libre, et cette vérification échouait presque toujours.
**Maintenant :** le panneau va **à 6 px du haut de l'écran** et prend toute la hauteur, avec 6 px de marge en bas. Il ne reste sous la barre que s'il touchait vraiment les boutons Roblox, en haut à gauche.
Ça marche aussi sur un petit écran simulé dans Studio (hauteur < 560 px).

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **SettingsUI** | ZF, ZG : nouvelle règle pour la marge du haut, et des marges plus petites. |
