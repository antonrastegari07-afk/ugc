# 💰 v153 — RevenueFix153 : prix du pays comptés, réduction des membres NON déduite

Remplace **RevenueFix152**. Tu n'as rien à faire si RevenueFix152 n'a jamais été installé.

## Installation

Si RevenueFix152 est installé, retire-le d'abord :
```lua
require(game.ServerStorage.INSTALLERS_v152.RevenueFix152)("uninstall")
```
Puis installe RevenueFix153 :
```lua
require(game.ServerStorage.INSTALLERS_v153.RevenueFix153)()
```
Pour désinstaller : `require(game.ServerStorage.INSTALLERS_v153.RevenueFix153)("uninstall")` (ou Ctrl+Z).
Si RevenueFix152 est encore là, l'installeur refuse et te donne la commande ci-dessus. Rien n'est modifié dans ce cas.

## Script modifié
**ServerScriptService ▸ ECONOMY STATS** (3 changements). Seules les statistiques de revenus changent : aucun achat, aucun point, aucune récompense ne change.

## Pourquoi
Il y a deux sortes de réductions :
- **Prix du pays** (prix régionaux) : le joueur paie moins, **et tu touches moins**. On compte donc le prix payé.
- **Réduction des membres** (Roblox Plus / Premium, 10 à 20 %) : **Roblox te la paie**. Tu touches comme sans réduction, donc on **ne la déduit pas**.

## Comment c'est calculé
- **Dev products :** le reçu Roblox donne le prix payé.
  - Joueur non membre : on compte ce prix tel quel.
  - Membre : si le reçu montre une réduction en plus du prix de son pays, on remet le prix d'avant la réduction.
  - Pour choisir entre 10 % et 20 %, on prend celui qui colle au « niveau de prix » du pays du joueur (donné par Roblox). Sans ce niveau, on prend 10 %, le plus prudent.
  - Jamais plus que le prix catalogue.
- **Gamepass** (Roblox ne donne pas de reçu) : on compte prix catalogue × niveau de prix du pays du joueur.
  - Ce niveau est lu à son arrivée avec `GetUsersPriceLevelsAsync`, comme Roblox le conseille.
  - Si Roblox ne le donne pas : rapport payé / catalogue de ses derniers reçus, sinon prix catalogue (comme avant).
  - Ces montants restent marqués « estimés ».

⚠️ Roblox ne dit pas exactement comment la réduction membre apparaît dans le reçu. Le calcul ne dépasse donc jamais le prix catalogue, et il ne touche à rien quand le reçu correspond déjà au prix du pays.
