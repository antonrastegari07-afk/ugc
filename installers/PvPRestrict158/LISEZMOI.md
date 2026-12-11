# ⛔ v158 — PvPRestrict158 : restriction PvP plus juste + historique admin + zone PvP fermée aux restreints

Remplace **PvPRestrict152**. Les données des joueurs sont gardées (même DataStore `PvPRestrict_v1`).

## Installation (dans l'ordre)
1. Retirer l'ancienne version :
```lua
require(game.ServerStorage.INSTALLERS_v152.PvPRestrict152)("uninstall")
```
2. Vérifier (facultatif) :
```lua
require(game.ServerStorage.INSTALLERS_v158.PvPRestrict158)("check")
```
3. Installer :
```lua
require(game.ServerStorage.INSTALLERS_v158.PvPRestrict158)()
```
Désinstaller : `require(game.ServerStorage.INSTALLERS_v158.PvPRestrict158)("uninstall")` (ou Ctrl+Z).

Si PvPRestrict152 est encore là, l'installeur refuse et le dit (rien n'est modifié).

## Ce qui change
- **Paliers plus justes :**
  - 15 min → 1 h → 24 h → 24 h → ban PvP, comme avant ;
  - **chaque semaine sans nouvelle restriction enlève 1 palier**. Par exemple, après 3 restrictions puis 2 semaines calmes, la prochaine compte comme la 2e (1 h) ;
  - l'ancienne règle « remis à 0 après 30 jours » est retirée ;
  - un ban PvP déjà tombé reste jusqu'à ce qu'un admin le retire avec `_G.PvPRestrict.Clear(userId)`. L'historique est gardé.
- **Historique dans le profil admin :** nouvelle carte « ⚔️ PvP RESTRICTIONS » qui montre :
  - l'état : autorisé, restreint (avec le temps restant) ou banni ;
  - le palier actuel ;
  - le total des restrictions et la date de la dernière ;
  - la date de la prochaine baisse de palier ;
  - les 10 dernières sanctions (durée, palier, ce qui a été détecté, levée par un admin).
- **Anti-triche admin (🚨 A-CHEAT) :** nouvel onglet **⚔️ PvP** avec 3 classements :
  - Restrictions (le total) ;
  - Last (la dernière restriction) ;
  - Bans.

  Toucher un joueur ouvre sa fiche.
- **Zone PvP :**
  - un joueur restreint ou banni qui entre dans la zone PvP (`Workspace ▸ SpeedZone`) par un autre chemin que le bouton (fly, saut…) est renvoyé à son checkpoint, avec le message ;
  - il ne reçoit pas d'armes, et les autres joueurs ne voient pas de notif « joined » ;
  - le renvoi utilise le téléport sûr du jeu, donc il garde ses outils. Si le téléport rate, il réapparaît à son checkpoint 3 s plus tard.
- **Notif « joined the 1v1 PVP » :**
  - elle s'affiche seulement quand le serveur t'a vraiment mis en arène ;
  - restreint, refusé ou spam du bouton : pas de notif (une seule au maximum).
- **Message au joueur :** contient directement le texte d'appel (« DM us and include evidence — a short video… »).

## Scripts créés / modifiés
- **Créés :**
  - `ServerScriptService ▸ PvPRestrict158` : le système ;
  - `StarterPlayerScripts ▸ PvPRestrictNotice158` : la fenêtre, avec le même nom d'interface qu'avant (compatible avec AdminPvP157).
- **Modifiés :**
  - les 6 mêmes endroits que la v152 : `anti fly/tp server`, `tp1v1 new gestion` (×4) et `cross-server 1v1` ;
  - `Workspace ▸ SpeedZone ▸ zone 1v1` : un restreint qui entre dans la zone en est sorti ;
  - `1v1 notif player joined and left` : la notif attend la vraie entrée ;
  - `Admin server` : la fiche PvP dans le profil, et les classements PvP ;
  - `Admin client` : la carte du profil et l'onglet ⚔️ PvP.

## Vérifié
- Syntaxe et désinstallation au caractère près pour chaque script.
- Aucune nouvelle variable globale : `_G.PvPRestrict` existait déjà.
- Aucune boucle permanente.
- Aucun point touché.
- Le serveur décide de tout.
- Les classements ne sont écrits que quand une sanction tombe.

## À tester
1. Joueur restreint (tester en Studio avec un compte test) :
   - cliquer sur PvP → la fenêtre s'affiche, sans notif « joined » ;
   - spammer le bouton → toujours pas de notif ;
   - voler jusqu'à la zone PvP → il est renvoyé à son checkpoint.
2. Joueur normal : PvP → la notif « joined » s'affiche une fois.
3. Panel admin ▸ profil d'un joueur → carte « ⚔️ PvP RESTRICTIONS ».
4. Panel admin ▸ 🚨 A-CHEAT ▸ ⚔️ PvP.
