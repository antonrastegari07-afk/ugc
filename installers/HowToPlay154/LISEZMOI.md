# 📘 v154 — HowToPlay154 : How to Play (GPU allégé, panneaux 16:9 plus grands, boutons sans contour)

> ⚠️ **Remplacé par HowToPlay155 (v155)**. Désinstalle HowToPlay154, puis installe HowToPlay155.

Remplace **HowToPlay153** (et la 152).

## Installation (une ligne à la fois)
```lua
require(game.ServerStorage.INSTALLERS_v153.HowToPlay153)("uninstall")
```
```lua
require(game.ServerStorage.INSTALLERS_v154.HowToPlay154)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v154.HowToPlay154)("uninstall")` (ou Ctrl+Z).
Si une ancienne version est encore là, l'installeur refuse, ne change rien et donne la commande à lancer.

## Créés / modifiés
- **Créé : StarterPlayerScripts ▸ HowToPlay154** (LocalScript).
- **Créé : Workspace ▸ HowToPlayAds154** : 2 panneaux pub, **12 × 6,75 studs (16:9)**, rangés dans le ciel.
- **Modifié : UI_FOCUS_CONFIG** : How to Play `BlurSize = 0`. Le zoom reste ; le flou est fait par HowToPlay154.

## Ce qui change par rapport à la 153
- **GPU :**
  - avant, le flou ET le flou de profondeur étaient allumés en même temps ;
  - maintenant, **un seul** est allumé à la fois, et le flou de profondeur (le plus cher) seulement quand les panneaux sont là ;
  - **garde automatique :** si, avec le flou de profondeur, les images/s baissent nettement (image plus longue que 1/48 s **et** +25 %), il est coupé jusqu'à la fin de la session. Les panneaux restent, le décor n'est plus flou derrière.
- **Bande en haut / en bas des panneaux :** supprimée. Le panneau est en 16:9, comme l'image de la pub, donc l'image remplit tout.
- **Panneaux plus grands :** marges de 6 % de l'espace libre (au moins 3 % de la hauteur d'écran). Ils ne touchent jamais la fenêtre ni le bord de l'écran.
- **Boutons Play / Tutorial :** plus aucun contour. Le relief vient seulement du socle plus foncé. Les couleurs, le dégradé et les coins ne changent pas.
- **Sécurité des pubs (statut AFK) :**
  - il faut une **vraie action** pour être « actif » ;
  - le focus de la fenêtre, un micro-mouvement de souris ou un stick qui dérive ne comptent plus ;
  - si le serveur dit AFK (attribut `IdleAFK`, ex. après un reload AFK), il n'y a aucun panneau ;
  - jeu en arrière-plan : panneaux rangés.
  - Marche seul ; encore plus fiable avec **PlayerCount154**.
- **Corrigé :** la 153 utilisait `GetJoinData` côté client, ce que Roblox ne permet pas (serveur seulement). C'est maintenant le serveur qui détecte le reload AFK.

## À tester
1. Ouvre le How to Play avec les stats (Ctrl+Shift+F5 / Performance Stats) et regarde le GPU : il doit être plus bas qu'avec la 153.
2. Les panneaux :
   - plus de bande sombre en haut ni en bas ;
   - un peu plus grands ;
   - toujours avec des marges.
3. Play et Tutorial : pas de contour ; ils s'enfoncent au clic.
4. Change la taille de la fenêtre Studio : les panneaux se replacent en douceur.
