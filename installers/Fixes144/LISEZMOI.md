# v144 — Fixes144 : la lunette s'affiche enfin + glisser le doigt pour viser

> ✅ **À installer APRÈS la v143** (ordre : … → v142 → v143 → v144). La v143 doit être installée.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v144.Fixes144)("check")
require(game.ServerStorage.INSTALLERS_v144.Fixes144)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v144.Fixes144)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Un seul script est modifié : **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController**.
Pas de points gagnés ou perdus, aucune nouvelle boucle, rien de nouveau envoyé au serveur.

## 1. La lunette ne s'affichait pas (erreur de la v143)

En visée, on voyait seulement le zoom. La v143 **créait** bien l'écran de la lunette, mais ne le posait **jamais** dans l'interface du joueur (une ligne manquante). C'est corrigé (L1).

L2 : les tailles d'écran sont arrondies à des pixels entiers. Ça évite une erreur sur les écrans à échelle non entière.

## 2. Glisser le doigt sur le bouton de visée = tourner la vue

Pour le **Sniper** et le **Barrett** sur mobile (le mode « maintenir pour viser, relâcher pour tirer ») :

- tu **maintiens** le bouton de visée : tu es dans la lunette ;
- tu **glisses le doigt** sans le lever : la vue tourne, comme avec le bouton de tir, avec la même sensibilité de visée ;
- tu **relâches** où tu veux, même hors du bouton : un tir part, puis tu sors de la lunette.

Si le bouton de visée est recréé pendant que tu tiens la lunette (respawn, etc.), tu sors proprement de la lunette. La visée ne reste pas bloquée.

| Modif | Rôle |
|---|---|
| L1 | La lunette est affichée à l'écran. |
| L2 | Tailles d'écran en pixels entiers. |
| L3 / L4 / L5 | Le doigt posé sur le bouton de visée fait tourner la vue en glissant. |
| L6 | Bouton recréé pendant la visée : sortie propre de la lunette. |
