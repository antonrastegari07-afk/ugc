# Fix190 (v190) — corrige les bugs créés par les fix v184 à v189

À installer APRÈS les installeurs v184 à v189 (ils doivent rester installés).

## Les 2 commandes (barre de commande de Studio)

Vérifier (ne change rien) :

    require(game.ServerStorage.INSTALLERS_v190.Fix190)("check")

Installer :

    require(game.ServerStorage.INSTALLERS_v190.Fix190)()

Annuler : `require(game.ServerStorage.INSTALLERS_v190.Fix190)("uninstall")`

## Ce qui est corrigé

1. **Shop UGC dans l'ordre par défaut au lieu de l'ordre du panel admin** (créé par la v189).
   Depuis la v189, les cartes sont construites sur plusieurs images. L'ordre de l'admin arrive du serveur
   pendant ce temps (surtout dans Studio et pour les premiers joueurs d'un serveur), avant que le shop
   l'écoute → il était raté. Maintenant le shop relit l'ordre une fois la construction finie.
2. **Badges NEW** : même cause, même correction (ils sont relus à la fin de la construction).
3. **Shop ouvert pendant la construction** (dans les 1res secondes) : la grille, le 1er UGC sélectionné,
   les likes et le carrousel « points » se mettaient en place seulement à la réouverture. Maintenant tout
   de suite.
4. **Notifs 1v1 « joined / left »** (v184) : un joueur qui entrait, sortait et rentrait en moins de 2 s
   gardait la notif « left ». Maintenant seule la MÊME notif répétée est bloquée.

## Revérifié sans bug trouvé (rien à changer)

- v184 : tag « creator » (kills, quêtes, events), relais tracers / roquettes (tous les champs de tes armes
  passent), dégâts RPG, zone missile, votes de map, billboards de points, anti-flood (aucun script du jeu
  n'approche la limite).
- v185 : classements construits en scrollant (FIND ME, FRIENDS, VIP), board des redeems UGC (ordre, scroll,
  molette).
- v186 : glows construits à la 1re ouverture, dégradés du shop en pause quand il est fermé.
- v187 : dégradés seulement quand une carte change d'état ; events Halloween / Noël : même règle que le
  serveur (config + date + 2 jours de marge).
- v188 : classements rangés par le streaming.

Les gains de performance des v184 à v189 sont tous gardés.
