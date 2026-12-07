# v134 — Fixes134 : boutons PvP sous les menus + What's New au style de Settings

> ✅ **À installer APRÈS la v133** (ordre : v128 → v129 → v130 → v133 → v134).

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v134.Fixes134)("check")
require(game.ServerStorage.INSTALLERS_v134.Fixes134)()
```

Désinstaller : `require(game.ServerStorage.INSTALLERS_v134.Fixes134)("uninstall")` (ou Ctrl+Z). Tout revient exactement comme avant.
Tu peux relancer l'installeur autant de fois que tu veux : il ne crée pas de doublons.

## 1. Boutons PvP par-dessus les fenêtres : pourquoi, et la correction

Il y avait **deux causes** :

1. **Le système de focus (StarterGui ▸ UIFocusSystem)** cache tout le HUD quand une fenêtre s'ouvre, **sauf les notifications**, qu'il remonte **au-dessus** de la fenêtre. Sa règle : « toute interface **créée** pendant qu'une fenêtre est ouverte est une notification ». Or les boutons de tir, de rechargement et de visée sont **recréés** quand on équipe une arme ou qu'on change un réglage. S'ils apparaissaient pendant qu'une fenêtre était ouverte, ils étaient donc pris pour une notification et passaient par-dessus.
2. **L'ordre d'affichage** : les boutons étaient à 20, alors que Settings est à 11. Ils passaient donc au-dessus de Settings.

| Script | Modif | Pourquoi |
|---|---|---|
| StarterGui ▸ UIFocusSystem ▸ **UI_FOCUS_CONFIG** | M4 : nouvelle liste `C.ControlScreenGuis` qui contient les boutons PvP (tir, rechargement, visée, vue, saut, sprint, glissade, munitions, Exit Arena…). | Ces interfaces ne sont **jamais** des notifications. |
| StarterGui ▸ UIFocusSystem ▸ **FocusEngine** | M1 à M3 : lit cette liste. Ces interfaces ne sont jamais remontées au-dessus d'une fenêtre : elles restent cachées dessous, comme le reste du HUD. | Cause n° 1. |
| StarterPlayerScripts ▸ **MobilePvPButtons** | L2 à L4 : l'ordre d'affichage des boutons PvP passe de 20 à **10**, sous Settings (11) et sous toutes les autres fenêtres. L1 ajoute seulement le repère d'installation. | Cause n° 2, et une sécurité en plus. |

Les boutons restent au-dessus du HUD de combat (barre de vie, scores, munitions), donc ils sont toujours cliquables en jeu.

## 2. What's New au style de Settings (voir `maquette134_whatsnew.png`)

Script : StarterPlayerScripts ▸ **EVENT INFO** (joueur), modifs K1 à KN. Seule l'apparence change : les clics, le texte en blocs, les vues, l'event et les notifications fonctionnent comme avant.

- **Boutons 3D de Settings** (« Notify Me », le bouton carré des notifications et le **X**) : même dégradé, même socle et même enfoncement au clic. Le X est rouge comme dans Settings. Le bouton des notifications est bleu quand on peut les activer, gris sinon.
- **Plus de changement de couleur au survol**, comme dans Settings.
- **Fond** : le même noir que Settings (il reste opaque, comme tu l'avais demandé). Plus de contour gris autour du panneau.
- **Titre** : blanc, en FredokaOne, comme « SETTINGS ».
- **Cartes** : exactement les cartes de Settings (fond blanc très léger, arrondi 10), sans contour gris. Une publication **nouvelle** garde un fin contour doré pour la repérer.
- **Textes** : date, vues et messages en Builder Sans, avec le gris de Settings. Traits fins et barre de défilement de Settings.
- Fond assombri derrière le panneau : le même que Settings.

## Tests

1. **Mobile, en PvP** : ouvre Settings, puis change un réglage d'arme (la visée par exemple). Les boutons PvP ne passent plus par-dessus. Ferme Settings : ils reviennent.
2. Meurs ou change d'arme pendant qu'une fenêtre est ouverte : les boutons restent cachés sous la fenêtre.
3. **What's New** : ouvre la cloche. Les boutons sont en 3D comme dans Settings et s'enfoncent quand on appuie. Les cartes ont le même style que Settings.
