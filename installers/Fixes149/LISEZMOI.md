# v149 — Fixes149 : plus de saut de vue avec la lunette + traînée qui part du bas

> ✅ **À installer APRÈS la v148** (ordre : … → v147 → v148 → v149).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v149.Fixes149)("check")
require(game.ServerStorage.INSTALLERS_v149.Fixes149)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v149.Fixes149)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Un seul script est modifié : **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController**.
Pas de points gagnés ou perdus, aucune boucle, rien de nouveau envoyé au serveur.

## 1. Plus de saut de vue en entrant / sortant de la lunette (visée lock)

**Cause :** en visée épaule, la caméra passe de l'épaule à l'œil. Ce changement de place se voyait comme un saut de vue.

**Correction :** un très court **« clignement »**, comme quand on colle l'œil à une vraie lunette :
- le verre de la lunette passe au **noir** pendant une fraction de seconde ;
- la caméra change de place **pendant ce noir** ;
- le verre s'ouvre ensuite sur la vue de la lunette.

Même chose à la sortie. Résultat : aucun saut visible. En 1re personne, la caméra ne change pas de place, donc seul ce clignement très court s'ajoute.

## 2. La traînée de la balle part du bas de la lunette

Dans une vraie lunette, le canon est **sous** l'œil : la traînée de la balle part donc du **bas** de l'image vers la cible. Avant, elle partait du canon de l'arme 3D, qui se trouvait plus haut.

- **Chez toi :** dans la lunette, la traînée part du bas du verre et va jusqu'à l'impact.
- **Chez les autres joueurs :** rien ne change, ils voient toujours la traînée partir de ton arme.
- **Hors lunette :** rien ne change.
