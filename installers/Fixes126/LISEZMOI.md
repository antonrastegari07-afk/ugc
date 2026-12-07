# v126 — Fixes126 : boutons PvP mobile

> **La v126 contient TOUT ce que tu avais demandé pour la v125, avec 3 retouches en plus.** N'installe **pas** la v125 : installe seulement la v126.
>
> Les 3 retouches :
> - **Exit Arena** plus grand (×1,3) et un peu plus à gauche ;
> - bouton **TIRER** plus gros (100 → 114) ;
> - bouton **ADS** un tout petit peu plus petit (104 → 96).

## Installation (sur ton jeu actuel, v124 installée)

```lua
require(game.ServerStorage.INSTALLERS_v126.Fixes126)("check")
require(game.ServerStorage.INSTALLERS_v126.Fixes126)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v126.Fixes126)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| WeaponSystem ▸ **WeaponMechanics** | M1 / M2 : le sprint est **activé par défaut**. Il ne se coupe que si le joueur appuie sur le bouton sprint. | Demandé : sprint toujours ON sur mobile. Le bouton sert maintenant à le **couper**. |
| ReplicatedStorage ▸ **SettingsConfig** | C1 : nouvelle rubrique **PVP BUTTONS** avec un bouton **EDIT** (sur mobile seulement). | Pour ouvrir l'éditeur des boutons. |
| StarterPlayerScripts ▸ **SettingsUI** | S1 : les lignes `mobileOnly` sont cachées sur PC. S2 / S3 : nouveau type de ligne **action** (un bouton qui lance une fonction). S4 : avant d'ouvrir l'éditeur, les réglages sont sauvegardés et Settings se ferme proprement. | Le bouton « Edit PvP Buttons ». |
| ServerScriptService ▸ **time** | T1 : nouveau réglage sauvegardé `SettingPvPButtons` (texte de 300 caractères max, valeur de départ `"default"`). | Pour garder la disposition du joueur **pour toujours**. Le serveur vérifie la valeur : impossible de tricher. |
| StarterPlayerScripts ▸ **MobilePvPButtons** (nouveau) | Le look, la place et la taille des boutons PvP, la pilule des munitions, le saut PvP, le popup d'offres en PvP et l'éditeur. | Tout le reste de la demande (détails ci-dessous). |

**Rien n'est cassé ni supprimé.** Les boutons du jeu (tir, recharge, ADS, view, sprint, glissade, Exit Arena) restent les mêmes : le script change seulement leur **look et leur place**. Leur fonctionnement, leurs dégâts et leurs points ne changent pas. Sur PC, le script ne fait rien du tout.

## Ce que voit le joueur sur mobile, en PvP

Voir `icones/maquette_annotee.png`.

- **Look** : des disques gris semi-transparents avec l'icône découpée dedans. Ils deviennent plus foncés quand on appuie. Sprint et ADS ont un **anneau jaune** quand ils sont actifs.
- **Disposition (comme ta référence)** :
  - **TIRER** au milieu, en gros ;
  - **ADS** en grand (un peu moins que le tir), en haut à droite ;
  - **SPRINT** plus haut (il est ON de base, on appuie pour le couper) ;
  - **VIEW** petit, en haut ;
  - **RECHARGER** petit, à gauche ;
  - **GLISSADE** en bas à gauche du groupe ;
  - **SAUT** en grand, en bas à droite ;
  - **Exit Arena**, plus grand, sous la barre du haut.
- **Saut** : en PvP, un nouveau bouton remplace celui de Roblox. Si on le **maintient**, le perso saute en continu. Le **double saut** marche toujours. Hors PvP, le bouton de Roblox revient.
- **Munitions** : une petite pilule au-dessus de l'inventaire (`30 / 30`) avec une barre jaune. Le chiffre devient rouge à 0.
- **Popup d'offres** : caché en PvP sur mobile. Quand on quitte le PvP, il revient **exactement** comme avant (ouvert s'il était ouvert, fermé s'il était fermé).

## L'éditeur (Settings ▸ PVP BUTTONS ▸ EDIT)

- Il s'ouvre **en plein écran** et cache les autres menus pendant l'édition.
- **Toucher** un bouton pour le choisir, puis le **glisser** pour le déplacer.
- Le **curseur** permet de changer sa taille (de 60 % à 160 %).
- **Save** : la disposition est gardée pour toujours. **Reset** : retour à la disposition de base. **Cancel** : on annule.
- Quand on ferme l'éditeur, Settings se rouvre.

## Icônes

Les ID que tu m'as donnés sont déjà dans le script (table `ICONS` en haut de MobilePvPButtons) :

| Bouton | ID |
|---|---|
| sprint | 74387863487405 |
| slide | 83273718836942 |
| jump | 138586114678364 |
| reload | 112404916017745 |
| fire | 95066935785737 |
| view | 71254662827228 |
| ads | 100884207211651 |

⚠️ **Si une icône reste vide** en jeu, c'est sûrement un ID de **Decal** et pas d'**Image**. Pour le corriger :
1. Colle l'ID dans la propriété `Image` d'une ImageLabel dans Studio.
2. Studio le convertit tout seul en un autre ID.
3. Mets ce nouvel ID dans la table `ICONS`.

Les fichiers PNG des icônes (512 px, sans pixels visibles) sont dans `icones/`.

## Réglages (en haut de MobilePvPButtons)

- `DEFAULT` : la place et la taille de base de chaque bouton, en pixels d'un écran de référence de 584 px de haut. Les boutons s'adaptent à tous les écrans.
- `DISC` : la couleur et la transparence des disques.
- `SIZE_MIN` / `SIZE_MAX` : les limites du curseur de taille.

## Performance

Le script n'utilise **aucune boucle permanente**, seulement des événements. Le seul « à chaque image » est le saut en continu, et il n'existe **que pendant qu'on tient** le bouton saut.
