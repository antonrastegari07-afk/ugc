# 🧹 Ce que tu peux supprimer (vérifié sur ton fichier du 11/12)

Avant de supprimer quoi que ce soit, **fais une copie du fichier** (File ▸ Save to File As…).
Tailles = taille des scripts. Les modèles et les meshes en plus ne sont pas comptés.

## ✅ Supprimable sans risque
- **ServerStorage ▸ tous les dossiers `BACKUP_…`** (148 dossiers, ≈ **95 Mo**) : c'est presque tout le poids.
  - Ce sont seulement des copies de sécurité faites par les installeurs.
  - La désinstallation (`"uninstall"`) n'en a **pas** besoin : elle se sert du module INSTALLERS.
  - Chaque nouvelle installation en refait un (ex. `BACKUP_Perf163_…`) : tu pourras aussi le supprimer.
- **ServerStorage ▸ GunKit_Archive** (≈ 2 Mo) : aucun script ne s'en sert.
- **ServerStorage ▸ WorkspaceScriptsBackup** (≈ 1,2 Mo) **+ WorkspaceScriptsConverter** : supprime les deux ensemble.
  Les effets (spots, briques clignotantes) gardent leurs Tags et continuent de marcher.
- **ServerStorage ▸ GlowBackup** (≈ 0,6 Mo) : aucun script ne s'en sert.
- **Anciennes armes** dans ServerStorage, aucun script ne s'en sert :
  - « Sniper_0ld one piece » ;
  - « Deagle_old one piece » ;
  - « AK47_0ld and one piece » ;
  - « ShotGun_old one piece ».
- **ServerStorage ▸ « Santa _ancien_ »** et **« CHRISTMAS_EVENT_CONFIG_ancienne_v1 »**.
- **ReplicatedStorage ▸ « RobuxPromptFX _old one_ »** : il est envoyé à chaque joueur pour rien.
- **Paquets d'installeurs dont l'installeur est déjà désinstallé** :
  - INSTALLERS_v155, v156, v159, v160, v161 ;
  - ce sont tous d'anciens How to Play, remplacés par v162.

## ⛔ À GARDER
- **ServerStorage ▸ SkinsArchive** : SessionToolCarry s'en sert. 11 skins n'existent **que** là :
  - AK47 : Gold Dragon, Purple Skeleton ;
  - Deagle : Pirate Gun, RayGun ;
  - ShotGun : FAAAH, Spas12 ;
  - Sniper : Atomic, NoScope, Sci-Fi, Silenced, Trash.

  Si tu le supprimes, les joueurs qui ont ces skins les perdent.
- **ServerStorage ▸ AdminClientScripts.** : c'est ton panneau admin.
- **INSTALLERS_v143 à v154, v157, v158, v162, v163** : leurs fix sont installés. Sans eux, tu ne peux plus les désinstaller. Ils sont petits.
