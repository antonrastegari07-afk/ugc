# 👁️ v152 — Vue PvP en 1re personne par défaut (aussi sur mobile)

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.FirstPerson152)("check")
require(game.ServerStorage.INSTALLERS_v152.FirstPerson152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.FirstPerson152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Script modifié :** **ReplicatedStorage ▸ WeaponSystem ▸ WeaponSharedState**.

C'est **seulement le mode de vue des armes PvP** : 1re personne (visée) ou 3e personne verrouillée. C'est le même choix que le bouton VIEW ou la touche B. La caméra de l'obby ne change pas.

- PC et mobile : 1re personne par défaut. La console ne change pas.
- Les joueurs qui ont **déjà choisi** une vue la gardent (réglages sauvegardés respectés).

**Revenir comme avant :** dans WeaponSharedState, mets `MOBILE_FIRST_PERSON_DEFAULT = false`, ou désinstalle.
