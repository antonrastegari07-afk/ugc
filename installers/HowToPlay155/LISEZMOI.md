# 📘 v155 — HowToPlay155 : How to Play qui s'ouvre et se ferme comme Settings, panneaux pub fiables

> ⚠️ **Remplacé par HowToPlay156 (v156)**. Désinstalle HowToPlay155, puis installe HowToPlay156.

Remplace **HowToPlay154** (et les 152, 153).

## Installation (une ligne à la fois)
```lua
require(game.ServerStorage.INSTALLERS_v154.HowToPlay154)("uninstall")
```
```lua
require(game.ServerStorage.INSTALLERS_v155.HowToPlay155)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v155.HowToPlay155)("uninstall")` (ou Ctrl+Z).
Si une ancienne version est encore là, l'installeur refuse, ne change rien et donne la commande à lancer.

## Créés / modifiés
- **Créé : StarterPlayerScripts ▸ HowToPlay155** (LocalScript) : la fenêtre, la vue figée et les panneaux.
- **Créé : ServerScriptService ▸ HowToPlayJoin155** (Script) : dit au client si le joueur vient de lancer le jeu ou s'il est arrivé par un téléport (reload AFK…). Seul le serveur peut le savoir.
- **Créé : Workspace ▸ HowToPlayAds155** : 2 panneaux pub, **8,4 × 4,725 studs** (16:9), rangés dans le ciel.
- **Modifié : How to Play ▸ … ▸ HtpButton ▸ animations** : plus de chute de 1,5 s avec rebond. C'est HowToPlay155 qui anime toute la fenêtre.
- **Modifié : UI_FOCUS_CONFIG** : How to Play `BlurSize = 0` (comme avant).

## Ce qui change par rapport à la 154
- **Ouverture / fermeture comme Settings et Streak :**
  - à l'ouverture, la fenêtre monte un peu, avec un petit rebond (0,3 s) ;
  - à la fermeture, elle descend un peu puis disparaît (0,22 s), quelle que soit la façon de la fermer : Play, Tutorial ou le bouton du haut.
- **Les panneaux font exactement le même mouvement que la fenêtre.** À chaque image, ils lisent la position de la fenêtre. Ils apparaissent et disparaissent en même temps qu'elle.
- **Corrigé : les panneaux qui restaient après la fermeture.**
  - Une animation pouvait continuer toute seule après le rangement.
  - Maintenant, un panneau n'est déplacé que pendant que la fenêtre est ouverte ou en train de se fermer. À la fin de la fermeture, il est toujours rangé.
- **Corrigé : les panneaux lents à apparaître en début de partie.**
  - Avant, il fallait attendre 12 s et faire une action.
  - Maintenant, un joueur qui vient de lancer le jeu compte comme actif dès qu'il voit la fenêtre.
- **Corrigé : les panneaux qui parfois n'apparaissaient pas.**
  - Ils sont plus petits en studs, donc posés plus près de la caméra et moins souvent cachés par le décor (la taille à l'écran ne change pas).
  - Si la caméra n'est pas encore prête au début de la partie, le script réessaie toutes les 0,3 s.
- **Vue et mouvements rendus à l'instant** où on clique Play, Tutorial, ou dès que la fenêtre commence à se fermer.

## Sécurité des pubs (inchangée ou plus stricte)
- **Pas de panneau quand le joueur est arrivé par un reload AFK ou un téléport,** tant qu'il n'a pas fait une vraie action (touche, clic, doigt, vraie souris…).
- **Pas de panneau non plus :**
  - si le serveur dit AFK (avec PlayerCount154) ;
  - après 60 s sans action ;
  - quand le jeu est en arrière-plan ;
  - si Roblox interdit les pubs pour ce joueur.

## À tester
1. Ouvre et ferme le How to Play (Play, Tutorial, bouton du haut) : même animation que Settings, et les panneaux bougent avec la fenêtre.
2. Juste après le clic sur Play : tu peux bouger et tourner la vue tout de suite.
3. Ouvre et ferme vite, plusieurs fois : aucun panneau ne doit rester.
4. Rejoins le jeu : les panneaux arrivent en même temps que la fenêtre.
