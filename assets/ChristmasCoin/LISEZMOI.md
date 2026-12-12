# Pièce de Noël (ChristmasCoin)

Faite à partir de la pièce d'Halloween : **même forme, même taille**. Seul le centre change.
- La citrouille devient un **flocon cartoon** en relief : blanc → bleu glacier, avec un contour bleu marine épais et un reflet brillant.
- Le fond du centre est **bleu nuit**, avec des petites étoiles.
- L'anneau qui brille passe de l'orange au **blanc**.
- Le bord et la tranche passent en **bleu ciel**, avec de fins traits bleu foncé. Ce bleu est plus soutenu que la neige, donc la pièce reste bien visible.

![aperçu](apercu.png)

## Fichiers
| Fichier | Rôle |
|---|---|
| `ChristmasCoin.fbx` | la pièce 3D, textures incluses |
| `textures/Coin_Color.png` | couleurs (ColorMap) |
| `textures/Coin_Normal.png` | relief fin (NormalMap) |
| `textures/Coin_Rough.png` | rugosité (RoughnessMap) |
| `textures/Coin_Metal.png` | métal (MetalnessMap) |
| `textures/Coin_Emissive.png` | ce qui brille : anneau, étoiles, flocon léger (EmissiveMask) |
| `ChristmasCoin_icon.png` | icône de la pièce pour l'UI (fond transparent) |
| `outils/` | les scripts qui ont généré la pièce, pour la refaire si besoin |

## Mise en place dans Roblox Studio
1. Onglet **Avatar** (ou **Home**) ▸ **Import 3D**, puis choisis `ChristmasCoin.fbx` et clique **Import**.
2. Dans **ReplicatedStorage**, crée un **Folder** nommé exactement `ChristmasEventAssets`.
3. Mets le modèle importé dedans et renomme-le exactement `ChristmasCoin`.
4. Ouvre le MeshPart ▸ **SurfaceAppearance** et vérifie les 4 textures (Color, Normal, Roughness, Metalness). S'il en manque une, importe le PNG du dossier `textures/` et mets-le dans la bonne case.
5. Pour la lueur, mets `textures/Coin_Emissive.png` dans le champ **Emissive Mask** du SurfaceAppearance, si Studio ne l'a pas fait tout seul. C'est la même chose que pour la pièce d'Halloween.

Le script `ChristmasEvent_Client` trouve la pièce tout seul. Il la remet debout, à la bonne taille (`CoinSize`), et règle la lueur (`CoinGlow`). Si le dossier n'existe pas, il dessine une pièce de secours.

## Icône (facultatif)
Importe `ChristmasCoin_icon.png` (Asset Manager ▸ Images), copie son ID, puis colle-le dans
`ReplicatedStorage ▸ CHRISTMAS_EVENT_CONFIG ▸ C.Coin.Icon = "rbxassetid://..."`.
