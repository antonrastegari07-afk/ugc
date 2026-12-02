# 🛠️ Installeurs v101 (base : actual_version100.rbxl)

## Installation (2 minutes)
1. Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v101.rbxmx`
   → crée `ServerStorage ▸ INSTALLERS_v101` (des ModuleScripts qui ne tournent JAMAIS en jeu).
2. Affichage ▸ **Barre de commande**. Pour chaque correctif : d'abord `"check"` (ne change rien), puis l'installation.

```lua
require(game.ServerStorage.INSTALLERS_v101.CheckpointFix)("check")
require(game.ServerStorage.INSTALLERS_v101.CheckpointFix)()
require(game.ServerStorage.INSTALLERS_v101.LockAim)("check")
require(game.ServerStorage.INSTALLERS_v101.LockAim)()
require(game.ServerStorage.INSTALLERS_v101.Multiplicateurs)("check")
require(game.ServerStorage.INSTALLERS_v101.Multiplicateurs)()
```
Pour retirer : même ligne avec `("uninstall")`.

3. Teste en Play, puis **publie**. Tu peux supprimer `INSTALLERS_v101` après (les copies d'origine restent dans `ServerStorage ▸ BACKUP_…`).

## Garanties du moteur (`_Core`)
- **Tout ou rien** : chaque changement est cherché à un endroit exact du script. Si un seul repère est introuvable ou en double (ton script a changé depuis la v100), rien n'est modifié et le message dit lequel.
- **Copie d'origine** de chaque script modifié dans `ServerStorage ▸ BACKUP_<nom>_v1` (ne s'exécute pas).
- **Relançable** (déjà installé → ne fait rien) et **désinstallable** (retire uniquement ce qui a été ajouté, tes autres modifs sont gardées).
- Refuse de tourner pendant un test Play.

## Ce que chaque installeur modifie

| Installeur | Scripts touchés | Nouveau |
|---|---|---|
| `CheckpointFix` | `ServerScriptService ▸ checkpoints system` (11 changements), `ServerScriptService ▸ Admin server` (1 ligne) | — |
| `LockAim` | `ReplicatedStorage ▸ WeaponSystem ▸ WeaponController` (14 changements) | — |
| `Multiplicateurs` | `ServerStorage ▸ AdminClientScripts. ▸ Admin client` (1 bloc ajouté à la fin) | `ServerScriptService ▸ MultiplierRegistry` |

Chaque ajout est marqué dans le code : `[CPFix v1]`, `[LockAim v1]`, `[MultiReg v1]` (Ctrl+Shift+F pour les retrouver).

## Vérifications faites avant livraison (sur la v100)
- chaque repère trouvé exactement 1 fois ;
- syntaxe Luau du script modifié valide ;
- aucune variable non définie introduite ;
- la désinstallation redonne le script d'origine **à l'octet près**.

`build.py` refait toutes ces vérifications et régénère le `.rbxmx`.
