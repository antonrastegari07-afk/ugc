# v142 — Fixes142 : « Active Players » sous le bouton PvP réparé et fiable

> ✅ **À installer APRÈS la v141** (ordre : … → v140 → v141 → v142).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v142.Fixes142)("check")
require(game.ServerStorage.INSTALLERS_v142.Fixes142)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v142.Fixes142)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.

Pas de points gagnés ou perdus, aucune nouvelle boucle, rien de nouveau envoyé par les joueurs.

## La vraie cause : une faute de frappe qui arrêtait tout le script

Dans **Workspace ▸ SpeedZone ▸ zone 1v1**, la liste des armes contenait des **virgules en double** (`,,`), ajoutées avec les nouvelles armes (Barrett, Honeybadger, Mk47). En Lua, c'est une erreur. Le script **ne démarrait plus du tout**.

Ce script fait plusieurs choses, donc plusieurs fonctions étaient cassées en même temps :
- le texte **« X Active Players »** sous le bouton PvP ;
- les notifs **« joined / left the 1v1 PVP »** ;
- la **gestion du shift-lock** en PvP. Son script attendait pour toujours le signal `ZoneNotif`, créé par zone 1v1 ;
- le **retrait des armes PvP** quand on sort de la zone.

Tout remarche une fois la faute corrigée.

## Ce qui rend le compteur fiable

| Avant | Maintenant |
|---|---|
| Un compteur +1 / −1 qui pouvait se décaler. | Le compte est **refait à chaque fois** : les joueurs **en PvP** (attribut `InArena` du système d'arène), plus ceux dans la zone. |
| Seulement les joueurs qui **touchaient** la zone. Une arrivée par TP pouvait ne pas compter. | Entrée et sortie du PvP (bouton, TP, changement de serveur) : mise à jour **tout de suite**. |
| Le texte n'était écrit qu'au moment d'un changement. Un joueur qui arrivait, ou dont l'interface était recréée, voyait un texte figé. | Le serveur publie le nombre dans `ReplicatedStorage.ActivePvPPlayers`. **Chaque joueur repeint son texte** à chaque changement et quand son interface est recréée. |
| Un joueur qui quittait le jeu en étant en PvP restait compté. | Il ne compte plus. |

Texte **vert** s'il y a au moins 1 joueur, **blanc** s'il n'y en a aucun, comme avant.

| Script | Modif |
|---|---|
| Workspace ▸ SpeedZone ▸ **zone 1v1** | G1 : virgules en double corrigées. G2 : compte refait et publié. G3 : mise à jour à l'entrée / sortie du PvP. G4 : le joueur qui quitte ne compte plus. |
| StarterPlayerScripts ▸ **1v1 notif player joined and left** | G5 : le texte suit le nombre publié par le serveur, même après un respawn. |

## ⚠️ Pour la suite

Quand tu ajoutes une arme à la liste `WEAPONS_TO_REMOVE`, mets **une seule virgule** entre chaque arme : `["Arme A"] = true, ["Arme B"] = true,`
