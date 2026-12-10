# 📘 v153 — HowToPlay153 : How to Play (apparence d'origine) + vue figée + 2 panneaux pub

> ⚠️ **Remplacé par HowToPlay154 (v154)**. Désinstalle HowToPlay153, puis installe HowToPlay154.

Remplace **HowToPlay152**.

## Installation

Si HowToPlay152 est installé, retire-le d'abord :
```lua
require(game.ServerStorage.INSTALLERS_v152.HowToPlay152)("uninstall")
```
Puis :
```lua
require(game.ServerStorage.INSTALLERS_v153.HowToPlay153)()
```
Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v153.HowToPlay153)("uninstall")` (ou Ctrl+Z).
Si HowToPlay152 est encore là, l'installeur refuse et te donne la commande ci-dessus. Rien n'est modifié dans ce cas.

## Créés / modifiés
- **Créé : StarterPlayerScripts ▸ HowToPlay153** (LocalScript). Il ne modifie pas les scripts du How to Play.
- **Créé : Workspace ▸ HowToPlayAds153** : 2 panneaux pub (AdBoardL / AdBoardR), noirs, très fins, rangés loin dans le ciel.
- **Modifié : StarterGui ▸ UIFocusSystem ▸ UI_FOCUS_CONFIG** : pour la fenêtre How to Play, `BlurSize = 0`. Le zoom de UIFocus reste ; le flou est fait par HowToPlay153 pour que les panneaux restent nets.

## La fenêtre
- **Même apparence qu'avant :** couleurs, cartes, titres, icônes et coins ne changent pas.
- **Carte « 1. Earn Points » :** les 5 lignes sont corrigées, alignées et à la **même taille** (la plus grande qui rentre) :
  - Earn **1 point** every second
  - You can stay **AFK**
  - **+100 pts** per checkpoint & kill
  - Quests & daily rewards
  - **Rebirth** to earn points again
- **Boutons Play et Tutorial :** style 3D des Settings (socle plus foncé + appui au clic). Ils gardent leurs couleurs, leur dégradé, leur contour et leurs coins arrondis d'origine. Le reflet au survol marche toujours.
- **Le trait bleu à droite de la carte 1 est enlevé** : c'était la barre d'une liste vide.

## Pendant que la fenêtre est ouverte
- **La vue est figée** et le perso ne bouge plus, comme avec la caméra du PNJ Santa. Le joueur ne peut donc pas se décaler pour voir que les panneaux sont des parts.
- **Sur PC**, la vue suit très légèrement la souris, et les panneaux restent fixes dans le décor.
- **Fond flou** + zoom de UIFocus. Quand les panneaux sont là, le flou devient un flou de profondeur : le décor est flou, mais les panneaux restent **nets**.
- Tout est rendu à la fermeture. Si un autre script a pris la caméra entre-temps (tutoriel, PNJ…), on n'y touche pas.

## Les panneaux pub
- **Format :** de vrais panneaux Roblox (image seulement), de taille valide (9 × 6,2 studs), **sans cadre**.
- **Placement :**
  - à plat face à l'écran ;
  - centrés dans l'espace libre de chaque côté, avec des marges (ni collés à la fenêtre, ni au bord de l'écran) ;
  - ils grandissent en douceur à l'apparition ;
  - leur taille suit l'écran (PC, mobile, téléphone tourné, fenêtre redimensionnée), avec une animation douce.
- **Les autres joueurs ne les voient jamais :** chaque joueur déplace ses panneaux seulement sur son propre écran.
- **Seulement si :**
  - le joueur a touché à quelque chose dans la dernière minute ;
  - il est arrivé depuis au moins 12 s ;
  - il n'est **pas** arrivé par un reload AFK, ni par un téléport du jeu ;
  - Roblox autorise les pubs pour lui ;
  - rien ne cache le panneau.
- **Rangés** à la fermeture, ou après 60 s sans rien toucher. Ils reviennent au premier mouvement.

**Couper les pubs :**
- en direct : `workspace:SetAttribute("HowToPlayAds", false)` ;
- pour toujours : `ADS.Enabled = false` en haut du script HowToPlay153.

## À tester
1. Ouvre le How to Play :
   - même look qu'avant ;
   - les lignes de la carte 1 lisibles et à la même taille ;
   - les boutons Play et Tutorial s'enfoncent au clic.
2. Essaie de tourner la vue (souris, doigt) : impossible. Sur PC, bouger la souris fait bouger un tout petit peu la vue.
3. Ferme la fenêtre : la caméra et les mouvements reviennent normalement. Teste aussi le bouton Tutorial.
4. Change la taille de la fenêtre Studio, ou change d'appareil dans l'émulateur : les panneaux se replacent en douceur.
5. Dans Studio, les panneaux montrent au mieux le logo Roblox ou rien : Roblox ne sert pas de pub en test.
