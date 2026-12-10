# 💰 v152 — Revenus réels : réduction Premium et prix par pays

> ⚠️ **Remplacé par RevenueFix153 (v153)** : la réduction des membres Plus/Premium ne doit pas être déduite (Roblox la paie au créateur). Installe RevenueFix153 à la place.

## Installation

```lua
require(game.ServerStorage.INSTALLERS_v152.RevenueFix152)("check")
require(game.ServerStorage.INSTALLERS_v152.RevenueFix152)()
```

Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v152.RevenueFix152)("uninstall")` (ou Ctrl+Z).
Tu peux relancer l'installeur sans risque : il ne crée pas de doublons.
Les 14 installeurs v152 marchent ensemble **dans n'importe quel ordre** (testé : installer / retirer chacun sans casser les autres).

**Script modifié :** **ServerScriptService ▸ ECONOMY STATS**.

- **Produits développeur :** déjà exacts. Roblox donne le montant réellement payé (`CurrencySpent`), réduction de pays comprise.
- **Game passes :** Roblox ne donne pas le prix réellement payé. On l'estime maintenant avec le rapport « payé / prix catalogue » des derniers achats du joueur. Sans historique, on prend celui des 200 derniers achats du jeu, dès qu'il y en a au moins 5. Ces achats restent marqués « estimés ».

Seules les statistiques changent : aucun achat, aucun point, aucune récompense ne change.
