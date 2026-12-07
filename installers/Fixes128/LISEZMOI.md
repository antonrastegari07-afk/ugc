# v128 — Fixes128 : tout ce qui manquait + boutons PvP réparés + What's New refait

> ✅ **À installer sur ton jeu actuel** (celui de `wrong.rbxl`, avec la v127 installée).
> La v128 contient **aussi les corrections de la v124**, que tu n'avais jamais installées. Il ne faut **pas** installer la v124 ni la v125 en plus.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v128.Fixes128)("check")
require(game.ServerStorage.INSTALLERS_v128.Fixes128)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v128.Fixes128)("uninstall")` (ou Ctrl+Z). Tout revient exactement comme avant.
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

## Pourquoi tu ne voyais pas le tri des likes

Le tri « My likes » faisait partie de la **v124**, mais ton jeu ne l'a pas (ni la v125). Toutes les corrections de la v124 sont donc **incluses dans la v128**, refaites sur la version actuelle de tes scripts.

## Scripts modifiés et pourquoi

| Script | Modif | Pourquoi |
|---|---|---|
| StarterPlayerScripts ▸ **MobilePvPButtons** | B2 / B3 / B4 / B6 : les boutons sont placés dans la **zone sûre de l'écran**. | **Boutons coupés sur le côté** : la v127 plaçait les boutons sur tout l'écran physique, y compris sous l'encoche et les coins arrondis du téléphone. Roblox coupe ce qui dépasse de la zone sûre. |
| (même script) | B7 / B8 : nouveau format de sauvegarde « v2 ». Une ancienne disposition est ignorée, et les boutons reviennent à leur place de base. | **Sprint plus gros et mal placé** : l'ancien éditeur avait sauvegardé une disposition dans l'ancien repère, qui ne correspond plus. Tu n'avais rien touché, c'est bien un bug. Tu peux refaire ta disposition dans l'éditeur. |
| (même script) | B5 / BA : nouveau compteur de munitions (détails plus bas). | Demandé : pas de barre jaune, moins arrondi, chiffres animés. |
| (même script) | B9 : le popup **« FREE +1000 »** (StarterGui ▸ Reward_ads) est caché en PvP sur mobile, comme les offres. Il revient exactement comme avant hors PvP. | Il passait par-dessus les boutons. |
| StarterPlayerScripts ▸ **PVPmapvoting** | P1 à P6 (v124) : plus de panneau de vote vide et figé, et round winner réparé. | Voir la v124. |
| CombatSystem ▸ **CombatServer** | S1 (v124) : le modèle du gagnant garde ses attaches. | Perso du round winner en morceaux. |
| UGCshop ▸ **UGC SHOP GENERATOR** | U1 / U2 (v124) : tri **« My likes »** en **1ʳᵉ position** du FILTER. | Demandé |
| WeaponSystem ▸ **WeaponController** | A1 (v124) : le viseur disparaît en ADS sur mobile, console et manette. | Demandé |
| ReplicatedFirst ▸ **Loading screen** | L1 à L5 (v124) : nouveaux tips, vérifiés dans le code. | Demandé |
| StarterPlayerScripts ▸ **EVENT INFO** (joueur) | N1 à NB : le panel What's New est refait (détails plus bas). | Demandé |
| ServerScriptService ▸ **EVENT INFO** (serveur) | V1 : longueur max du texte d'une publication : 1500 → **3000**. | Le texte en blocs prend un peu plus de place (les en-têtes des blocs). |
| AdminClientScripts ▸ **Admin client** | D1 à D7 : l'éditeur de publication a un **éditeur de texte en blocs**, et l'aperçu montre les blocs comme en jeu. | Demandé : simple à utiliser. |

Il n'y a **aucune boucle permanente** : tout fonctionne avec des événements. Rien ne donne ni n'enlève de points, et rien n'est supprimé.

## Munitions (voir `icones/maquette128_annotee.png`)

- **Plus de barre jaune.**
- Coins **beaucoup moins arrondis**. Ce n'est plus un ovale, c'est un rectangle aux coins doux.
- **Les chiffres défilent** comme sur un vrai compteur :
  - quand tu tires (30 → 29), le nouveau chiffre arrive **par le haut** ;
  - quand tu recharges (0 → 30), il arrive **par le bas**.
  - L'animation dure 0,11 s. Seuls les chiffres qui changent bougent.
- « / 30 » est plus petit et gris. Le nombre devient **rouge à 0**.

## What's New (voir `icones/maquette128_whatsnew.png`)

### Côté joueur

- Le panel est **opaque**, avec les couleurs du panneau **Settings** (fond noir-bleu, cartes grises, arrondi 12).
- **Nouvelle police** : les titres sont en Fredoka (comme Settings), le texte en **Builder Sans**, beaucoup plus lisible.
- **Plus lisible sur mobile** : avant, le panel était trop haut pour un téléphone en paysage, donc Roblox réduisait tout à ~70 %. Il est maintenant plus large et moins haut : il tient à **100 %**, et le texte est en plus **plus gros** (17 au lieu de 15).
- Les anciennes publications s'affichent comme avant, mais avec la nouvelle police.

### Côté admin : le texte en blocs

Dans ton panel admin ▸ 🔔 WHAT'S NEW ▸ une publication, la zone TEXTE est maintenant une liste de **blocs**.

1. En bas, appuie sur **+ Titre**, **+ Texte**, **+ Liste**… Le bloc s'ajoute à la fin.
2. Écris dedans.
3. Choisis :
   - le **type** : **Titre**, **Sous-titre**, **Texte**, **Important** (un encadré), **Liste** (une ligne = une puce •), **Petit** (texte gris discret), **Ligne** (un séparateur) ;
   - la **couleur** : **A** = la couleur normale du type, ou une des 9 pastilles ;
   - la **taille** : XS, S, **M** (normale), L, XL.
4. **▲ ▼** pour changer l'ordre. **✕** deux fois pour supprimer un bloc.
5. L'**aperçu** en dessous montre exactement ce que verra le joueur.

Chaque type a sa propre police : Titre en Fredoka, Sous-titre et Important en gras, Texte et Liste en normal, Petit en fin.

**Ancienne publication** : son texte s'affiche dans l'ancien champ, avec un bouton **✨ PASSER AU TEXTE EN BLOCS**. Ce bouton la convertit en un bloc « Texte ». Les balises `<b>`, `<font>`… sont alors enlevées, car les blocs gèrent eux-mêmes la couleur et la taille. Si tu n'appuies pas, rien ne change.

## Après l'installation

- **Boutons PvP** : la disposition revient à celle de base, **une seule fois**, à cause du changement de format. Si tu l'avais modifiée, refais-la dans Settings ▸ PVP BUTTONS ▸ EDIT.

## Tests

1. **Mobile, en PvP** : aucun bouton n'est coupé sur les côtés, même sur un téléphone avec encoche. Le sprint est à sa place, avec sa taille normale.
2. **Munitions** : tire, puis recharge. Les chiffres défilent vers le haut ou vers le bas, sans barre jaune.
3. **Popup « FREE +1000 »** : caché en PvP, il revient en sortant de l'arène.
4. **Shop UGC** : like 2 UGC, puis FILTER ▸ « My likes » : ils sont en haut.
5. **Vote** : rejoins un serveur PvP pendant le compte à rebours : pas de panneau vide.
6. **Round winner** : le perso est complet, respire, tourne lentement.
7. **What's New** : crée une publication avec un Titre, un Texte, un Important et une Liste, puis publie. Ouvre la cloche sur un téléphone : tout est lisible sans zoomer.
