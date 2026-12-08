# v146 — Fixes146 : la croix est là où ça tire, lunette fixe, plus d'alerte

> ✅ **À installer APRÈS la v145** (ordre : … → v143 → v144 → v145 → v146).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v146.Fixes146)("check")
require(game.ServerStorage.INSTALLERS_v146.Fixes146)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v146.Fixes146)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Pas de points gagnés ou perdus, aucune boucle, rien de nouveau envoyé au serveur.

## 1. La croix n'était pas là où la balle part

La balle part au centre de la vue 3D, comme le curseur normal. Le curseur est placé dans la zone « sûre » du téléphone (sans l'encoche et les bords arrondis). La lunette, elle, couvre l'écran entier, et je plaçais sa croix avec les coordonnées de la zone sûre. Résultat : la croix était décalée de la largeur de la marge (en haut à gauche sur ta capture).

Maintenant, la croix est calculée **dans le même repère que le curseur**, puis reportée dans l'écran entier. **La croix = la position du curseur normal = là où la balle part.** Le noir couvre toujours tout l'écran.

## 2. Plus rien ne bouge dans la lunette

J'ai supprimé les **ombres simulées** au bord du cercle (les anneaux gris). Le bord est **net**, avec un fin liseré sombre.

Tout est **fixe** : cercle, réticule et noir sont placés une fois, puis réécrits seulement si la taille de l'écran change. Pendant l'entrée et la sortie, seule la transparence change. Lunette ouverte, le jeu ne recalcule plus rien.

## 3. L'alerte « Exponential deferred event growth » et le lag à la sortie

**Cause :** la barre d'inventaire (CustomBackpack) se rallume dès qu'un script l'éteint. Mon code de la v145 la réeteignait aussitôt, et les deux scripts se renvoyaient la balle sans fin. C'est ça qui faisait l'alerte et le lag.

**Correction :**
- Les autres interfaces sont éteintes **une seule fois** à l'entrée dans la lunette. Elles ne sont **jamais forcées** : si un script en rallume une, on le laisse faire. Aucun conflit possible.
- La barre d'inventaire est cachée **par son propre script**, avec un nouvel attribut `ScopeHideBackpack` sur le PlayerGui, comme pour l'écran de mort et les fenêtres. Elle revient quand on sort de la lunette.
- À la sortie, tout est remis comme avant.

## Scripts modifiés

| Script | Modif |
|---|---|
| ReplicatedStorage ▸ WeaponSystem ▸ **WeaponController** | K1 : lunette réécrite (centre exact, tout fixe, bord net, interfaces éteintes sans conflit). |
| StarterPlayerScripts ▸ **CustomBackpack** | K2 / K3 : la barre se cache pendant la lunette (attribut `ScopeHideBackpack`). |

Réglages en haut du bloc `[Fixes146]` (table `SCOPE`) :
- taille du cercle ;
- couleur du réticule ;
- liseré du bord ;
- liste des interfaces gardées (`Keep`).
