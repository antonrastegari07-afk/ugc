# 📘 v162 — HowToPlay162 : panneaux affichés aussi dans une vue restreinte

Remplace **HowToPlay161** (et les versions 152 à 160).

## Installation (dans l'ordre)
1. Retirer l'ancienne version :
```lua
require(game.ServerStorage.INSTALLERS_v161.HowToPlay161)("uninstall")
```
2. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v162.HowToPlay162)()
```
Vérifier avant (facultatif) : `require(game.ServerStorage.INSTALLERS_v162.HowToPlay162)("check")`.
Désinstaller : `require(game.ServerStorage.INSTALLERS_v162.HowToPlay162)("uninstall")` (ou Ctrl+Z).

## Le problème
Dans une vue restreinte (pas de place derrière le joueur), la caméra reste près du joueur. La place des panneaux, environ 15 studs devant la caméra sur les côtés, est alors dans ou derrière des murs. Un panneau caché n'est pas permis, donc il n'était pas posé.

## La correction
- **Comme l'option « Invisicam » de Roblox :**
  - les quelques pièces qui cachent un panneau (murs, plafond, décor) deviennent invisibles pour ce joueur seulement ;
  - le panneau est alors entièrement visible ;
  - elles réapparaissent dès que le panneau est rangé : à la fermeture, quand le joueur est AFK, à la réapparition…
- **Pour ce joueur seulement :**
  - c'est `LocalTransparencyModifier`, la même propriété que Roblox utilise pour cacher les murs devant la caméra ;
  - rien ne change sur le serveur ni pour les autres joueurs ;
  - les collisions ne changent pas.
- **Un sol n'est jamais caché** : sinon tout le sol pourrait disparaître.
- **Il n'y a plus de panneau seulement si :**
  - du terrain le cache (Roblox ne permet pas de cacher le terrain) ;
  - un sol est devant le centre du panneau ;
  - plus de 40 pièces le cachent.
- **Inchangé :**
  - la caméra reculée quand il y a de la place ;
  - le zoom de 1,1 s et le flou ;
  - la caméra jamais figée.

## Vérifié
- Syntaxe et désinstallation au caractère près.
- Aucune nouvelle variable globale.
- Aucune boucle permanente.
- Aucun point touché.
- Les pièces cachées sont toujours remises quand le panneau est rangé.

## À tester
1. Rejoindre à un checkpoint dans un endroit fermé : les 2 panneaux sont là, et les murs derrière eux sont invisibles pour toi.
2. Fermer : les panneaux glissent sur les côtés, puis les murs réapparaissent.
3. Rejoindre en plein air : comme avant (caméra reculée, puis le zoom).
