# v136 — Fixes136 : écran de mort propre, plus de tir en glissant, boutons bleu ciel + réglages du look, Settings plus grand, respawn arme en main + nouvelle bulle

> ✅ **À installer APRÈS la v135** (ordre : v128 → v129 → v130 → v133 → v134 → v135 → v136).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v136.Fixes136)("check")
require(game.ServerStorage.INSTALLERS_v136.Fixes136)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v136.Fixes136)("uninstall")` (ou Ctrl+Z). Tout revient exactement comme avant, et le script créé est supprimé.
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

Ces changements ne touchent à rien d'autre : pas de points gagnés ou perdus, pas d'achat, aucune boucle permanente (tout réagit à des événements).
Côté serveur, une seule règle change : la bulle casse quand tu tires. Le calcul des dégâts ne change pas.

## 1. Écran de mort : ni inventaire, ni boutons PvP

| Script | Modif | Pourquoi |
|---|---|---|
| **NOUVEAU** StarterPlayerScripts ▸ **PvPRespawnHelper** | Il pose l'attribut `DeathScreen` sur ton joueur quand tu meurs, et l'enlève quand tu réapparais. | Les autres scripts savent ainsi quand l'écran de mort est affiché. |
| StarterPlayerScripts ▸ **CustomBackpack** | Y1, Y2 : l'inventaire se cache pendant `DeathScreen`. | L'inventaire restait affiché sur l'écran de mort. |
| StarterPlayerScripts ▸ **MobilePvPButtons** | XC, XD : tous les boutons PvP se cachent pendant `DeathScreen` (tir, recharge, visée, VIEW, inspect, sprint, glissade, saut, Exit Arena), puis reviennent **exactement** comme avant. | Les boutons restaient affichés sur l'écran de mort. |

## 2. Auto-tir : rien n'a changé (comme demandé)

Le **temps de remplissage** de la barre d'auto-tir n'a jamais été modifié. Ce qui a changé en v131, c'est le **rayon** du cercle de visée, que tu as voulu garder **réduit**.
La barre ne se remplit que tant qu'un joueur est **dans** ce cercle. Le cercle est plus petit, donc la cible en sort plus souvent, la barre repart de zéro, et ça paraît plus long. **Aucune modification dans cette version.**

## 3. Un doigt qui glisse sur un bouton ne le déclenche plus

Avant, tu tournais la caméra en glissant le doigt, tu passais sur le bouton de tir… et ça tirait.
Maintenant, un bouton réagit **seulement à un doigt posé directement dessus**. Un doigt qui arrive en glissant est ignoré, quel que soit le bouton.
Concrètement : si le doigt s'est posé il y a plus de 0,25 s, ou s'il a déjà bougé de plus de 28 px, ce n'est pas un appui.

| Script | Modif |
|---|---|
| WeaponSystem ▸ **WeaponSharedState** | Y7 : nouvelle fonction `IsFreshTouch`. `ClaimTouch`, utilisé par tir, recharge, visée, VIEW et saut, refuse maintenant un doigt qui glisse. |
| WeaponSystem ▸ **WeaponMechanics** | Y8, Y9 : même règle pour le **sprint** et la **glissade** (ils n'utilisaient pas `ClaimTouch`). |
| StarterPlayerScripts ▸ **MobilePvPButtons** | X7 : le look « appuyé » ne s'allume pas non plus pour un doigt qui glisse. |

## 4. Look des boutons : bleu ciel quand on appuie

- **Toucher un bouton** : le disque devient **bleu ciel** et l'icône (le trou) devient **blanche opaque**. C'est comme la référence.
- **Visée (ADS) et sprint activés** : même look bleu ciel avec l'icône blanche, tant qu'ils sont actifs.
- Comment ça marche : un rond blanc (`PvPFill`) est caché derrière le trou de l'icône. Au repos, il est invisible et on voit le jeu à travers. Quand on appuie, il devient plein.

## 5. Personnalisation (Settings ▸ PVP BUTTONS ▸ EDIT)

Le panneau de l'éditeur est **plus haut** et on peut le faire défiler :
1. **Bouton choisi** : sa taille, comme avant.
2. **Look (all buttons)** : curseur **Transparency** (transparence au repos, de 0 à 85 %) et case **Outline** (contour blanc pour mieux voir les boutons). Un **aperçu** montre les trois états : Normal, Pressed, Active.
3. **Advanced colors**, fermé par défaut et en bas, parce que c'est moins important : couleur quand on appuie, couleur quand c'est activé (Aim, Sprint), couleur de l'icône quand on appuie.

Le look est sauvegardé avec **SAVE**, dans le même réglage que la disposition (`SettingPvPButtons`, ajout court `look=…`).
**CANCEL** ne change rien. **RESET** remet aussi le look par défaut.

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** | X2 à X6 : couleurs, sauvegarde et nouveau look. X8 à XB : saut et VIEW. XE : tout se repeint quand le réglage change. XF à XK : nouveau panneau de l'éditeur. |

## 6. Settings plus grand sur mobile

| Script | Modif |
|---|---|
| StarterPlayerScripts ▸ **SettingsUI** | YE : sur mobile, le panneau **monte dans la barre du haut** quand les boutons Roblox (à gauche) ne sont pas dessous. Il est **plus grand**, avec un texte moins serré, et utilise toute la hauteur libre au lieu de rapetisser. Sur PC, rien ne change. |

## 7. Les fenêtres cachent aussi l'inventaire

L'inventaire se forçait toujours à rester affiché, donc le système de focus ne pouvait pas le cacher.

| Script | Modif |
|---|---|
| StarterGui ▸ UIFocusSystem ▸ **UIFocusClient** | Y5, Y6 : quand une fenêtre est ouverte (Settings, boutiques, What's New, quêtes…), l'attribut `UIFocusHideBackpack` est posé sur le PlayerGui. |
| StarterPlayerScripts ▸ **CustomBackpack** | Y1, Y2 : l'inventaire se cache pendant ce temps. Y3 : petite fonction `SlotTool(i)` pour connaître l'arme de la case i (utilisée par le respawn). |
| StarterGui ▸ UIFocusSystem ▸ **UI_FOCUS_CONFIG** | Y4 : **exception pour le Rookie Guide** (`KeepBackpack = true`). Il peut demander d'équiper une arme, donc l'inventaire reste visible. Tu peux mettre `KeepBackpack = true` sur n'importe quelle autre fenêtre si besoin. |

## 8. Respawn en PvP arme en main + nouvelle bulle anti spawn-kill

Tes choix : **1A**, **2C (1 s)**, **3B**, **4B**.

- **Respawn** (PvPRespawnHelper) : tu réapparais avec **l'arme que tu tenais en mourant**. Si tu ne l'as plus, c'est la **1re arme de ton inventaire** (ordre de la hotbar). Seulement en arène, et seulement si tu n'as pas déjà pris une arme toi-même.
- **Bulle** :
  - elle casse quand tu **tires** ;
  - ou **1 s après** que tu commences à bouger ;
  - ou au bout de **5 s maximum** ;
  - ou si tu quittes l'arène.
  
  **Équiper une arme ne la casse plus.** La balle qui casse la bulle **fait ses dégâts normalement**.

| Script | Modif |
|---|---|
| ServerScriptService ▸ **sheild respawn** | YB, YC : `MoveGrace = 1.0`, `RemoveOnTool = false`. YD : plus de boucle `while … task.wait(0.05)`, on écoute le premier mouvement. La bulle se retire aussi quand l'attribut `SpawnShielded` passe à false. |
| WeaponSystem ▸ **WeaponServer** | YA : si le joueur qui tire (tir, rocket ou dégât envoyé) a la bulle, elle casse tout de suite. Le calcul des dégâts n'est pas modifié. |

Pour couper l'arme en main au respawn : dans **PvPRespawnHelper**, mets `AUTO_EQUIP = false`.

## Pas trouvé : le « double outline »

Je n'ai pas trouvé d'où venait le double contour sur mobile. Le nouveau look des boutons remplace l'ancien anneau. Si tu le vois encore, envoie-moi une capture.
