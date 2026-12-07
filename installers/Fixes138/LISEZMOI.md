# v138 — Fixes138 : 1re personne, plus de tête ni d'accessoires dans la caméra au respawn

> ✅ **À installer APRÈS la v137** (ordre : … → v136 → v137 → v138).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v138.Fixes138)("check")
require(game.ServerStorage.INSTALLERS_v138.Fixes138)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v138.Fixes138)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

Ce changement est 100 % local : les autres joueurs voient ton perso normalement. Pas de points, pas de serveur.

## Le bug

En 1re personne (mobile ou manette, arme en main), on voyait parfois **l'intérieur de sa tête et ses accessoires** dans la caméra après un respawn.

**Pourquoi :** le WeaponController cachait le perso **une seule fois**, puis ne revérifiait plus jamais. Au respawn :
- la tête et les accessoires arrivent **après** le perso (chargement de l'apparence), donc ils n'étaient jamais cachés ;
- la caméra de Roblox peut remettre la transparence à 0, et rien ne la recachait.

Depuis la v137, l'arme est en main tout de suite au respawn. La 1re personne commence donc avant la fin du chargement, et le bug arrivait plus souvent.

## La correction

| Script | Modif |
|---|---|
| WeaponSystem ▸ **WeaponController** | V1 : en 1re personne, la liste des pièces du perso reste à jour (`DescendantAdded`). À chaque image, on recache seulement ce qui a été réaffiché. C'est une simple lecture le reste du temps : pas de `GetDescendants` à chaque image, et rien ne tourne en 3e personne. L'arme garde sa propre règle. |
