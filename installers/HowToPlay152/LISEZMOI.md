# 📘 v152 — How to Play refait + 2 panneaux pub à côté

> ⚠️ **Remplacé par HowToPlay153 (v153)**. Désinstalle HowToPlay152, puis installe HowToPlay153.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.HowToPlay152)("check")
require(game.ServerStorage.INSTALLERS_v152.HowToPlay152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.HowToPlay152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Créés :**
- **StarterPlayerScripts ▸ HowToPlay152** (LocalScript) ;
- **Workspace ▸ HowToPlayAds152** : 2 panneaux pub **AdBoardL / AdBoardR**, rangés dans le ciel.

**Modifié :** **StarterGui ▸ UIFocusSystem ▸ UI_FOCUS_CONFIG**. La fenêtre How to Play n'a plus de flou ni de zoom (`CameraEffects = false`), pour que les panneaux à côté restent nets.

### La fenêtre
Même look : panneau bleu, titre vert, mêmes icônes. Les anciennes cartes sont **copiées** puis rangées :
1. **Earn Points**
   - +1 point every second, even AFK
   - +100 points per checkpoint & PvP kill
   - Bonus from quests, daily rewards & spins
   - Rebirth to earn checkpoints again
2. **Get Free UGC**
   - Spend your points in the UGC Shop
   - Redeem real Free UGC items!
3. **Need Help?** — Learn to earn faster, avec le bouton **Tutorial**.

Les boutons **Play** (vert) et **Tutorial** (orange) ont le style 3D des Settings : socle, dégradé, enfoncement au clic et son de clic. Leurs scripts d'origine ne sont pas touchés, donc le clic fait la même chose qu'avant.

### Les panneaux pub (le compromis)
- **Format :** de vrais panneaux Roblox (AdGui, **image seulement**), posés dans Studio, de taille valide (9 × 6,2 studs ; Roblox demande entre 8 × 4,5 et 32 × 18).
- **Placement :** à l'ouverture, le jeu les place **une fois**, chez ce joueur seulement, à gauche et à droite de la fenêtre. Ils ne suivent pas la caméra.
- **Seulement si :**
  - la fenêtre est ouverte ;
  - le joueur a touché clavier, souris ou écran dans la dernière minute ;
  - il n'est **pas** arrivé par un reload AFK ;
  - Roblox autorise les pubs pour lui (`PolicyService.AreAdsAllowed`) ;
  - rien ne cache le panneau (mur, décor) et il prend au moins 3 % de l'écran.
- **Rangés** dès que la fenêtre se ferme ou après 60 s sans rien toucher.

**Couper les pubs sans désinstaller :**
- en direct, dans la console serveur ou client : `workspace:SetAttribute("HowToPlayAds", false)` ;
- ou `ADS.Enabled = false` en haut du script HowToPlay152.
