# v151 — Fixes151 : lunette OK après la mort, ELIMINATED ne reste plus, glisser depuis un bouton tourne la vue

> ✅ **À installer APRÈS la v150** (ordre : … → v149 → v150 → v151).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v151.Fixes151)("check")
require(game.ServerStorage.INSTALLERS_v151.Fixes151)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v151.Fixes151)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Deux scripts sont modifiés :
- **ReplicatedStorage ▸ WeaponSystem ▸ WeaponController** (lunette après la mort + glisser depuis les boutons) ;
- **StarterPlayer ▸ StarterPlayerScripts ▸ KillConfirm** (texte ELIMINATED).

Aucune boucle ajoutée (que des événements), aucun point gagné ou perdu, rien de supprimé dans ton jeu.

## 1. La lunette ne marchait plus après une mort

**Cause.** Dans ton jeu, Roblox garde parfois le perso mort en mémoire, avec l'arme qu'il tenait. Le script de cette « ancienne » arme continuait de tourner. Pire, en se rangeant ou en disparaissant (mort, réapparition, armes redonnées par le serveur), une arme faisait un grand ménage **par nom** : elle effaçait tous les boutons mobiles et la lunette, **y compris ceux de la nouvelle arme** que tu venais de prendre en main (PvPRespawnHelper te la remet en main tout de suite). Le bouton de visée disparaissait, donc plus de lunette. Et une lunette effacée par un autre script n'était jamais recréée.

**Correction.**
- À la mort, l'arme de la vie précédente se **débranche complètement** : plus d'écoute de l'écran, plus de boucle, plus aucun effacement.
- Une arme qui n'est **pas en main** ne touche plus jamais aux boutons, à la lunette, à la souris ni au perso de l'arme tenue. Elle range seulement ses propres objets.
- Si un autre script efface quand même la lunette ou le bouton de visée, ils sont **recréés aussitôt** (une seule fois, sans boucle).
- À la mort, tout l'état de la lunette est remis à zéro : doigt maintenu, glisser, cache du perso.

## 2. Le texte ELIMINATED restait à l'écran

**Cause.** Le texte était lancé depuis le script de l'**arme**, minuteur « effacer dans 0,9 s » compris. Si tu mourais pendant qu'il était affiché, l'arme disparaissait avec son minuteur. Le texte restait donc pour toujours, même après la réapparition.

**Correction.** Tout se passe maintenant dans le script KillConfirm lui-même, qui ne meurt jamais. Par sécurité, la réapparition efface aussi le texte. Le DOUBLE KILL n'était pas touché par ce problème : il passe déjà par son propre script.

## 3. Mobile : glisser le doigt depuis un bouton tourne la vue

Comme avec le bouton de tir : si ton doigt se pose d'abord sur un bouton de jeu puis glisse, **la vue tourne**.

- **Boutons concernés :** saut (celui du PvP et celui de Roblox), recharge, sprint, glissade, vue, inspection, et visée pour les armes sans lunette. Le Sniper et le Barrett ont déjà leur propre glisse sur la visée.
- **Le bouton garde son action normale.** Un simple appui ne bouge pas la vue : il faut glisser d'au moins 12 pixels. La vue part ensuite de là, sans saut.
- **Pas de double rotation :** si un autre doigt tourne déjà la vue sur l'écran, c'est lui qui compte.
- **Jamais concernés :** les menus, les listes, les champs de texte, l'inventaire et le joystick.
- **Sécurité de tir conservée :** un doigt qui glisse sur le bouton de tir ne déclenche toujours pas de tir (v136).
- **Sensibilité :** la même que le glisser du bouton de tir, ta sensibilité de visée s'appliquant en visée.
- **Pour désactiver :** dans `CombatSettings`, mets `MobileLookFromButtons = false`.

## À tester dans Studio (mobile, émulateur)

1. Sniper ou Barrett : maintiens la visée → lunette ; relâche → tir.
2. Meurs (avec ou sans lunette). Après la réapparition, la lunette doit marcher **pareil**, plusieurs morts de suite.
3. Fais un kill et meurs juste après : ELIMINATED doit disparaître normalement.
4. Pose le doigt sur saut / recharge / sprint et glisse : la vue tourne. Un simple appui fait juste l'action.
