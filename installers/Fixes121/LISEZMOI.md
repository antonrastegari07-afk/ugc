# v121 — Fixes121

## Installation

⚠️ La **v120 (Fixes120) doit être installée avant**.

```lua
require(game.ServerStorage.INSTALLERS_v121.Fixes121)("check")
require(game.ServerStorage.INSTALLERS_v121.Fixes121)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v121.Fixes121)("uninstall")` (ou Ctrl+Z).

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| WeaponSystem ▸ **GunAnimator** | S1 : en 3ᵉ personne, l'animation de sprint n'est plus jouée (la marche continue). S2 : l'arme et les bras sont **baissés en douceur** en sprint, en tournant les 2 épaules autour du même axe, donc l'arme reste dans les mains. | L'animation de sprint 3ᵉ personne des nouvelles armes **levait** l'arme (+38° vers le haut). |
| WeaponSystem ▸ **GunAnimConfig** | G2 : `TPSprintAnim = false`, `TPSprintDown = 35` | Réglages (mets `TPSprintAnim = true` pour revenir à l'ancienne animation). |
| WeaponSystem ▸ **WeaponController** | B1/B2 : quand la visée lock cache un billboard (tes points), il est **recaché tout de suite** si un autre script le réaffiche. | Le script des billboards de tête le réaffichait à chaque mise à jour, et la visée ne le recachait qu'**1 fois par seconde**, d'où le **clignotement**. |
| WeaponSystem ▸ **WeaponController** | Q2 : ne re-locke pas la souris pendant qu'une fenêtre est ouverte. Q3 : la souris ne tourne plus la caméra à ce moment-là. | Curseur libre |
| StarterPlayerScripts ▸ **ArenaViewKeeper** | Q4/Q5 : pareil, en mode lock sans arme. | Curseur libre |
| WeaponSystem ▸ **WeaponSharedState** | Q1 : état « fenêtre ouverte ». Pendant ce temps : **pas de tir ni de visée** (un clic dans la fenêtre ne tire pas). Après la fermeture, le 1ᵉʳ mouvement de souris est ignoré pendant 0,1 s. | Pour que la reprise soit **fluide**, sans saut de caméra au re-lock. |
| WeaponSystem ▸ **WeaponVFX** | R1–R3 : la tête de la balle Rivals suit la balle **jusqu'à l'impact**. Elle est invisible dans les 2,5 premiers studs, et le flash d'arrivée est petit de près. | Tir rapide de près : la tête restait **figée en l'air** et le flash la faisait gonfler, et une boule restait collée au canon. C'était la « boule » de ta vidéo. |
| StarterPlayerScripts ▸ **ChatTips** | C3 : tip « Roblox Premium members get +10% points! » | Le Premium donne bien **+10 %** dans le calcul réel des points. |

**Nouveau :** LocalScript **CursorFreeUI** (StarterPlayerScripts).
- En mode lock (PC, en arène ou arme en main), quand une **fenêtre** s'ouvre, le curseur réapparaît et se débloque. Quand elle se ferme, tout reprend comme avant.
- Une « fenêtre », c'est un cadre qui *devient* visible, assez grand (22 % de l'écran), avec un fond et au moins un bouton. Le HUD n'est donc jamais pris pour une fenêtre.
- Pour forcer un cadre : attribut `CursorFree = true`. Pour en exclure un : `CursorFree = false`.
- Zéro boucle quand rien n'est ouvert (seulement des événements). La petite boucle qui garde le curseur libre n'existe que pendant qu'une fenêtre est ouverte.

## Premium : 10 % ou 15 % ?

Le **vrai calcul** des points (time.lua, boucle des points) donne **+10 %** au Premium et **+10 %** au groupe.
Les `1.15` que tu peux voir dans time.lua sont dans l'**anti-triche** : il estime le gain maximum avec une marge. Je n'y ai pas touché, car baisser cette marge pourrait créer de faux bans.

## Tests

1. **Nouvelle arme, 3ᵉ personne** : sprinte. L'arme descend en douceur, puis remonte quand tu arrêtes.
2. **Visée en lock** (clic droit) : tes points au-dessus de la tête disparaissent et ne clignotent plus.
3. **Lock en PvP** : ouvre les Settings, le shop, la streak, ou « How to unlock » (E). Le curseur apparaît, la caméra ne bouge pas, et cliquer ne tire pas. Ferme : le lock revient, sans saut de caméra. Teste avec et sans arme.
4. **Tracer Rivals** : tire en rafale tout près d'un mur. Il n'y a plus de boule en l'air ni collée au canon.
5. **Tips** : le tip Premium apparaît dans la rotation.
