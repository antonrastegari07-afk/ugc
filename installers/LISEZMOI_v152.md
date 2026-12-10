# v152 — 14 installeurs séparés (INSTALLERS_v152)

Glisse `INSTALLERS_v152.rbxmx` dans **ServerStorage**. Ensuite, dans la barre de commande de Studio, lance ces commandes pour chaque installeur voulu :

```lua
require(game.ServerStorage.INSTALLERS_v152.<Id>)("check")      -- vérifie sans rien toucher
require(game.ServerStorage.INSTALLERS_v152.<Id>)()             -- installe
require(game.ServerStorage.INSTALLERS_v152.<Id>)("uninstall")  -- retire
```

Les installeurs marchent **dans n'importe quel ordre**, et chacun s'enlève seul. Testé : toutes les combinaisons d'installation et de retrait sur les scripts partagés. À installer **après la v151**.

| Id | Ce que ça fait |
|---|---|
| `Perf152` | Moins de pics CPU (surtout mobile) |
| `AimClose152` | Aide à la visée mobile un peu plus forte de près |
| `ServerPanel152` | « Yes » ouvre bien le panel des serveurs ; boutons Join avec son, appui et texte d'état |
| `MapVote152` | Vote de map : tout caché sauf le vote + Leave à droite |
| `ArmFix152` | Bras gauche des nouvelles armes en 3e personne |
| `KillFast152` | Effet de kill instantané sur le curseur (seulement si sûr) |
| `ReloadSafe152` | Plus jamais dans le sol (reload AFK et TP checkpoint) |
| `PvPRestrict152` | Restriction PvP temporaire des tricheurs |
| `PvPButtonsGuard152` | Plus de boutons PvP restés à l'écran |
| `InvFix152` | Plus de trous dans la barre d'inventaire |
| `FirstPerson152` | Vue PvP en 1re personne par défaut (aussi sur mobile) |
| `PlayerCount152` | Compteur de joueurs (tous les serveurs) dans l'admin panel |
| `RevenueFix152` | Revenus réels (réduction Premium / prix par pays) |
| `HowToPlay152` | How to Play refait + 2 panneaux pub à côté |

Le détail de chaque installeur est dans `installers/<Id>/LISEZMOI.md`.

⚠️ Rien n'a pu être lancé dans Roblox ici. Avant de publier, teste en Play (PC + émulateur mobile) et en serveur privé.
