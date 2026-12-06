# v117 — Fixes117 (tri favoris, tracer Rivals, flocons, bug invisible, tips chat)

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v117.Fixes117)("check")
require(game.ServerStorage.INSTALLERS_v117.Fixes117)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v117.Fixes117)("uninstall")` (ou Ctrl+Z).
Il y a une sauvegarde dans `ServerStorage ▸ BACKUP_Fixes117_v1`.

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| ServerStorage ▸ AdminClientScripts. ▸ **Admin client** | F1 : nouveau chip de tri **« ⭐ Favorites first »** en **2e position** (juste après « 🕒 Newest ») ; F2 : ce tri met les feedbacks favoris en haut, puis les plus récents | Tri par favoris demandé |
| ReplicatedStorage ▸ WeaponSystem ▸ **WeaponVFX** | V0 : réglage `RivalsMaxWidth = 1.6` dans `VFX.Config` ; V1 : la largeur du tracer Rivals ne dépasse plus ce max (avant, elle grossissait jusqu'à ×2,5 avec la distance) | Taille max du tracer Rivals |
| (même script) | V2 : le **départ** de la balle Rivals suit le **bout du canon** à chaque image (comme le tracer Classic) | La balle ne se « détache » plus du gun quand on tourne sur soi-même |
| StarterPlayer ▸ StarterPlayerScripts ▸ **PersonalEffects** (Settings ▸ Falling Effects) | P1 : la « téléportation » (qui remplit la neige d'un coup) se détecte maintenant sur **ta position**, plus sur le volume de neige ; P0/P2 : cette rafale est limitée à **1 toutes les 3 s** | **Bug des flocons** : le volume de neige est devant toi (24–36 studs + jusqu'à 60 studs d'avance en courant). Quand tu te retournais, il passait derrière (plus de 80 studs), le script croyait à une téléportation et lâchait ~4 s de flocons d'un coup. Les flocons vivent ~10 s, donc en tournant ils s'empilaient de plus en plus. |
| StarterPlayer ▸ StarterPlayerScripts ▸ **ArenaViewKeeper** | K1 : en mode lock **sans arme**, remet la transparence locale du perso à 0 (toutes les 0,5 s, seulement si besoin) | En 1ʳᵉ personne, le perso est caché. Quand on passe en lock sans arme, Roblox ne le ré-affichait pas (caméra « Scriptable »), donc on devenait invisible. |

**Nouveau :** LocalScript **ChatTips** (StarterPlayerScripts).
- Il affiche un tip dans le chat 2 min après l'arrivée, puis toutes les 4 min.
- C'est local (seul le joueur le voit).
- Jamais pendant un 1v1.
- Pas de répétition tant que toute la liste n'est pas passée.

Les tips :
- inviter des amis (3 000 points chacun, jusqu'à 10) ;
- les armes permanentes de la streak (lues dans la config) ;
- le spin gratuit toutes les 24 h ;
- top 100 kills → Mk47 ;
- le groupe → Deagle ;
- le code Discord → 10 000 ;
- le feedback → 1 000 ;
- les Settings ;
- la vue B ;
- l'inspection V ;
- le Regen Coil.

## Réglages

- `VFX.Config.RivalsMaxWidth` (WeaponVFX) : taille max du tracer Rivals.
- ChatTips :
  - `ENABLED` (false = coupé) ;
  - `FIRST` / `INTERVAL` (secondes) ;
  - `COLOR` ;
  - la liste `TIPS`.
- Si le mode Potato contient `TracerFollow`, le suivi du canon est coupé et l'ancien mouvement revient.

## Limites

- Le suivi du canon marche pour **tes** tirs. Les tracers des **autres** joueurs partent toujours du point de tir reçu par le réseau.
- Rien n'est changé côté serveur : aucun point gagné ni perdu, aucun exploit possible.

## Tests

1. Admin ▸ Feedback : clique « ⭐ Favorites first » : les favoris sont en haut.
2. Tracer Rivals : tire loin, le trait ne devient plus énorme. Tourne sur toi-même en tirant : la balle part toujours du canon.
3. 1v1 sans arme : mets-toi en 1ʳᵉ personne, puis passe en lock : le perso reste visible.
4. Mets Settings ▸ Falling Effects = Snow, puis tourne sur toi-même (en courant aussi) pendant 20 s : la quantité de flocons reste stable.
5. Attends 2 min dans le lobby : un tip 💡 apparaît dans le chat.
