# v129 — Fixes129 : sprint et glissade à leur place, munitions, animation de rechargement

> ⚠️ **À installer APRÈS la v128** (elle met à jour des scripts modifiés par la v128).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v129.Fixes129)("check")
require(game.ServerStorage.INSTALLERS_v129.Fixes129)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v129.Fixes129)("uninstall")` (ou Ctrl+Z). On revient exactement à la v128.

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** | C2 : chaque bouton est **mesuré** après l'affichage (sa place **et** sa taille), puis replacé si besoin. Il est revérifié quand son écran se rallume. C8 : tout est remesuré si l'écran change de taille. | **Le vrai bug du sprint** (voir plus bas). |
| (même script) | C4 : les munitions sont au-dessus du **milieu** de l'inventaire. Si un bouton les touche quand même, elles passent à sa gauche. | Le bouton recharger était **sur** le cadre des munitions. |
| (même script) | C6 / C7 : pendant le rechargement, **3 petits points sautent en vague** à la place du nombre. | Demandé |
| WeaponSystem ▸ **WeaponController** | R1 : au début et à la fin du rechargement, il pose un attribut `PvPReloading` sur le cadre des munitions. | C'est ce qui déclenche les 3 points. Rien d'autre ne change dans l'arme. |

Il n'y a **aucune boucle permanente**. Les 3 points sont des animations Roblox qui n'existent **que pendant** le rechargement, puis elles sont arrêtées.

## Le bug du sprint (et de la glissade qui avait disparu)

Le sprint et la glissade sont créés par WeaponMechanics, dans leur propre écran (`MechanicsGui`). Cet écran est **éteint tant qu'on n'a pas d'arme** et il est **recréé à chaque réapparition**.

Le script les plaçait au moment où cet écran était éteint, donc sans pouvoir vérifier le résultat. D'où :
- un sprint **plus gros** et **décalé** ;
- une glissade poussée **hors de l'écran**, donc invisible.

Les autres boutons n'ont pas ce problème : leur écran n'est jamais éteint.

**Maintenant :**
1. Dès que l'écran se rallume (quand tu sors une arme), le script mesure où chaque bouton s'affiche **vraiment**.
2. Il en déduit le décalage **et** l'échelle de cet écran.
3. Il replace le bouton exactement où l'éditeur le montre.

Il fait 3 essais au maximum, jamais en boucle. Ce que tu vois dans l'éditeur (Settings ▸ PVP BUTTONS ▸ EDIT) est donc ce que tu as en jeu.

## Studio : « ce ne sont pas mes boutons »

Ta disposition est sauvegardée avec tes réglages, dans les **DataStores**. Dans Studio, ils ne sont lus que si l'option est activée : **Game Settings ▸ Security ▸ Enable Studio Access to API Services**.
- **Sans cette option**, Studio part toujours de la disposition de base, et ce que tu sauvegardes n'est pas gardé.
- **Avec cette option**, c'est la même sauvegarde qu'en jeu.

Rappel : depuis la v128, une disposition faite **avant** la v128 n'est plus lue. Refais-la une fois dans l'éditeur.

## Tests (simulateur mobile de Studio, ou téléphone)

1. **Réapparais, puis sors une arme** : le sprint et la glissade sont à leur place, à la bonne taille, comme dans l'éditeur.
2. **Déplace le sprint dans l'éditeur, puis SAVE** : en jeu, il est au même endroit.
3. **Munitions** : le cadre est au-dessus du milieu de l'inventaire, et aucun bouton n'est dessus.
4. **Recharge** : 3 points sautent en vague, puis le nombre revient (30 / 30).
