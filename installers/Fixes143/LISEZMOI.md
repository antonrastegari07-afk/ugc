# v143 — Fixes143 : vraie lunette de sniper + tir au relâchement sur mobile

> ✅ **À installer APRÈS la v142** (ordre : … → v141 → v142 → v143).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v143.Fixes143)("check")
require(game.ServerStorage.INSTALLERS_v143.Fixes143)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v143.Fixes143)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Un seul script est modifié : **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController**.
Pas de points gagnés ou perdus, aucune nouvelle boucle, rien de nouveau envoyé au serveur (le tir passe par le chemin normal, avec les mêmes vérifications).

## 1. Pourquoi la lunette marchait mal

| Problème | Cause | Correction |
|---|---|---|
| Le noir n'allait pas jusqu'aux bords (encoche, coins) et le cercle était un peu décalé. | L'écran de la lunette ne couvrait que la zone « sûre » du téléphone. | Il couvre maintenant **tout l'écran** (`ScreenInsets = None`). Les bandes noires débordent de 4 px : aucune fente possible. |
| La lunette était floue ou ne s'affichait pas sur certains téléphones. | Elle était dessinée dans un **CanvasGroup** (rendu dans une texture). | Plus de CanvasGroup : uniquement des cadres simples, nets sur tous les appareils. |
| Pas de lunette en visée épaule (mode lock). | La lunette n'apparaissait qu'en 1re personne. | Elle apparaît aussi en visée épaule, avec le zoom de l'arme. |
| Sortie de lunette en mode lock : la souris se débloquait. | La remise à zéro de la souris ne tenait pas compte du lock. | Pas de remise à zéro en mode lock. |

## 2. Nouveau look (comme une vraie lunette)

Voir `apercu_lunette.png`.

- **Réticule duplex** : poteaux épais vers les bords, fils très fins au centre.
- Petits **repères de chute** sous le centre et **repères de vent** sur l'horizontale, comme sur une vraie lunette.
- Pas de point rouge, pas de cercle « dessiné » : le bord du tube s'assombrit **progressivement**.
- **Ombre du tube** : quand tu tournes vite, le cercle traîne un tout petit peu puis se recentre, comme l'œil derrière une vraie lunette. Le **réticule reste toujours sur l'axe du tir**, donc la précision ne change pas.
- **Entrée** : le noir arrive tout de suite et le cercle s'ouvre, comme quand on colle l'œil à la lunette.
- Perf : les cadres ne sont réécrits que si quelque chose change. À l'arrêt, rien n'est recalculé.

Réglages en haut du bloc `[Fixes143]` (table `SCOPE`) : taille du cercle, couleur du réticule, teinte du verre, force de l'ombre du tube (`Shadow = 0` la désactive).
Pour enlever la lunette en visée épaule : `ScopeOverlay = false` dans la config LockAim.

## 3. Mobile : maintenir = viser, relâcher = tirer

**Seulement sur mobile, et seulement pour les lunettes de sniper** : le **Sniper** et les armes au viseur « Sniper », comme le **Barrett**.

- Tu **poses le doigt** sur le bouton de visée : tu entres dans la lunette.
- Tu **relâches** : **un tir** part, puis tu sors de la lunette.
- Le tir part avant la sortie de la lunette, donc avec la précision de la visée.
- Si le doigt est annulé par le système (notification, etc.) : on sort de la lunette **sans tirer**.
- Pas de tir si tu n'étais pas vraiment dans la lunette (par exemple en 3e personne sans lock).
- Toutes les **autres armes** (y compris celles à lunette X4) gardent le fonctionnement normal : un toucher = visée on/off.
- PC et manette : rien ne change.

Réglage par arme (facultatif), dans la config ADS de l'arme : `HoldFire = true` pour forcer ce mode, `HoldFire = false` pour le désactiver.

## Modifs

| Modif | Rôle |
|---|---|
| S1 | Lunette refaite (plein écran, sans CanvasGroup, réticule duplex, vignettage, ombre du tube). |
| S2 | Affichage de la lunette aussi en visée épaule ; mise en page seulement quand c'est utile. |
| S3 / S4 | Option `ScopeOverlay` et zoom de la lunette en visée épaule. |
| S5 | La souris reste bloquée en mode lock à la sortie de la lunette. |
| S6 | Nettoyage quand on range l'arme. |
| S7 / S8 / S9 | Mobile : maintenir pour viser, relâcher pour tirer (sniper / Barrett uniquement). |
