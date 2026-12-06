# 🛠️ Installeurs v102 + v104 + v105 + v106 + v107 + v108 + v109 + v110 + v111 + v112 + v113

## 🆕 Paquet v113 (base : whole_game.rbxl) — fichier `INSTALLERS_v113.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v113.rbxmx`
(dossier `INSTALLERS_v113`). Le prochain paquet sera v114. Jeu arrêté, Barre de commande, UNE ligne :
```lua
require(game.ServerStorage.INSTALLERS_v113.NewGuns)()   -- APRÈS StreakUI_MAJ5 (v112)
```
Détails complets (créé / modifié / supprimé, tableau des 129 armes, tests, points incertains) : `NewGuns/LISEZMOI.md`.

| Installeur v113 | Scripts modifiés (et pourquoi) |
|---|---|
| NewGuns | **crée** ReplicatedStorage ▸ WeaponSystem ▸ GunTypes (animations / tir / visée par type), ServerStorage ▸ NewGuns (129 armes), ServerStorage ▸ RegenCoil (soin serveur anti-cumul + particules) · **modifie** WeaponController (mode Rafale ; rechargement annoncé au serveur), WeaponServer (munitions vérifiées serveur pour les nouvelles armes ; lance-roquette explosif), AnimLive (garde la visée calculée des nouvelles armes), StreakRewardsConfig (4 armes pour toujours : jours 30 / 45 / 65 / 80), Streak system (+rewards) (sauvegarde des armes pour toujours), tp1v1 new gestion (l'arène trouve les armes de NewGuns) · **supprime** rien |

---

## 📦 Paquet v112 (base : whole_game.rbxl) — fichier `INSTALLERS_v112.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v112.rbxmx`
(dossier `INSTALLERS_v112`). Jeu arrêté, Barre de commande, une ligne à la fois :
```lua
require(game.ServerStorage.INSTALLERS_v112.StreakUI_MAJ5)()       -- APRÈS StreakUI_FIN (v111) ou StreakUI_PERM (v110)
require(game.ServerStorage.INSTALLERS_v112.SettingsPlus_MAJ4)()   -- APRÈS SettingsPlus_MAJ2 (v106)
```

| Installeur v112 | Scripts modifiés (et pourquoi) |
|---|---|
| StreakUI_MAJ5 | streak + Howtoplay + Settings Buttons (point rouge qui pulse sur le bouton streak quand une récompense attend, comme la pastille des mises à jour ; si la streak n'arrive pas, le jeu la redemande toutes les 5 s), Streak system (+rewards) (fin du « loading… » à l'infini : la streak est renvoyée quand on revient sur le même serveur en moins de 20 s, quand une erreur arrive au chargement, ou quand le client la redemande ; elle est envoyée avant la sauvegarde) |
| SettingsPlus_MAJ4 | SettingsConfig, time, PersonalEffects (« Effect Amount » des particules à 60 % par défaut au lieu de 100 %) |

---

## 📦 Paquet v111 (base : whole_game.rbxl) — fichier `INSTALLERS_v111.rbxmx`
Pour qui a DÉJÀ installé StreakUI_MAJ2 (v107) mais pas encore v108 / v109.
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v111.rbxmx`
(dossier `INSTALLERS_v111`). Jeu arrêté, Barre de commande, UNE seule ligne :
```lua
require(game.ServerStorage.INSTALLERS_v111.StreakUI_FIN)()   -- APRÈS StreakUI_MAJ2 (v107) ; remplace v108 + v109
```
Résultat identique à StreakUI_PERM (v110). Ne PAS lancer v108 / v109 / v110 en plus.

| Installeur v111 | Scripts modifiés (et pourquoi) |
|---|---|
| StreakUI_FIN | streak + Howtoplay + Settings Buttons (bandeau doré « PERMANENT », jours permanents dorés qui scintillent, message « PERMANENT Reward! », ♾ gardé une fois dans la page « ? », bouton OK vert), StreakRewardsConfig (noms « (Permanent) ») |

---

## 📦 Paquet v110 (base : whole_game.rbxl) — fichier `INSTALLERS_v110.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v110.rbxmx`
(dossier `INSTALLERS_v110`). Jeu arrêté, Barre de commande, UNE seule ligne :
```lua
require(game.ServerStorage.INSTALLERS_v110.StreakUI_PERM)()   -- APRÈS StreakUI (v106) ; remplace v107 + v108 + v109
```
⚠️ Installeur TOUT-EN-UN : il fait d'un coup StreakUI_MAJ2 (v107) + StreakUI_MAJ3 (v108) + StreakUI_MAJ4 (v109).
Ne PAS lancer ces trois-là en plus (ils s'arrêteraient sans rien changer).

| Installeur v110 | Scripts modifiés (et pourquoi) |
|---|---|
| StreakUI_PERM | streak + Howtoplay + Settings Buttons (fenêtre sans contour ; bouton « ? » d'explication ; bandeau doré « PERMANENT » + jours permanents dorés qui scintillent ; message « PERMANENT Reward! » ; bouton OK vert), StreakRewardsConfig (100 jours + 6 récompenses « (Permanent) » : 40 Slap Hand · 50 ShotGun · 60 Speed Coil · 75 AK47 · 90 Gravity Coil · 100 Minigun), Streak system (+rewards) (récompenses gardées tant que la streak tient, retirées si elle est perdue), GamepassTools (ne retire jamais un objet de streak ; redonne l'objet de gamepass) |

---

## 📦 Paquet v109 (base : whole_game.rbxl) — fichier `INSTALLERS_v109.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v109.rbxmx`
(dossier `INSTALLERS_v109`). Jeu arrêté, Barre de commande, dans cet ordre :
```lua
require(game.ServerStorage.INSTALLERS_v107.StreakUI_MAJ2)()   -- récompenses permanentes (APRÈS StreakUI v106)
require(game.ServerStorage.INSTALLERS_v108.StreakUI_MAJ3)()   -- mot PERMANENT
require(game.ServerStorage.INSTALLERS_v109.StreakUI_MAJ4)()   -- bouton OK vert + jours permanents dorés
```

| Installeur v109 | Scripts modifiés (et pourquoi) |
|---|---|
| StreakUI_MAJ4 | streak + Howtoplay + Settings Buttons (le bouton OK de la fenêtre streak est vert ; il ne redevient plus gris foncé quand la streak est perdue ; les jours à récompense permanente sont dorés façon VIP : fond doré, anneau doré avec un reflet qui tourne, petites étincelles ✦ qui scintillent — animé seulement fenêtre ouverte) |

---

## 📦 Paquet v108 (base : whole_game.rbxl) — fichier `INSTALLERS_v108.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v108.rbxmx`
(dossier `INSTALLERS_v108`). Jeu arrêté, Barre de commande :
```lua
require(game.ServerStorage.INSTALLERS_v108.StreakUI_MAJ3)()   -- APRÈS StreakUI_MAJ2 (v107)
```

| Installeur v108 | Scripts modifiés (et pourquoi) |
|---|---|
| StreakUI_MAJ3 | streak + Howtoplay + Settings Buttons (le badge ♾ des jours permanents devient un bandeau doré avec le mot « PERMANENT » ; message « PERMANENT Reward! » sans signe ; le ♾ reste UNE fois, dans la page « ? » : « ♾️ PERMANENT Rewards », pour faire le lien), StreakRewardsConfig (noms des récompenses : « Slap Hand (Permanent) »… comme « (1 day) ») |

---

## 📦 Paquet v107 (base : whole_game.rbxl) — fichier `INSTALLERS_v107.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v107.rbxmx`
(dossier `INSTALLERS_v107`). Jeu arrêté, Barre de commande, une ligne à la fois :
```lua
require(game.ServerStorage.INSTALLERS_v107.SettingsPlus_MAJ3)()   -- APRÈS SettingsPlus_MAJ2 (v106)
require(game.ServerStorage.INSTALLERS_v107.StreakUI_MAJ2)()       -- APRÈS StreakUI (v106)
```

| Installeur v107 | Scripts modifiés (et pourquoi) |
|---|---|
| SettingsPlus_MAJ3 | SettingsUI (lecteur de musique : plus de liste des musiques, le titre est un texte centré ; le style est un petit bouton liste à droite du titre ; ◀◀ II ▶▶ centrés) |
| StreakUI_MAJ2 | streak + Howtoplay + Settings Buttons (plus de contour sur la fenêtre ; bouton « ? » qui explique simplement points, spins, boosts, armes 1 jour, récompenses permanentes ; badge ♾ sur les jours permanents ; message « Permanent Reward! »), StreakRewardsConfig (piste de 100 jours + 6 récompenses permanentes : 40 Slap Hand · 50 ShotGun · 60 Speed Coil · 75 AK47 · 90 Gravity Coil · 100 Minigun), Streak system (+rewards) (récompenses permanentes gardées tant que la streak tient, retirées si elle est perdue ; armes en 1v1, Slap Hand et coils dans le sac à chaque réapparition), GamepassTools (ne retire jamais un objet de streak ; redonne l'objet de gamepass après le retrait d'un objet de streak) |

---

## 📦 Paquet v106 (base : whole_game.rbxl) — fichier `INSTALLERS_v106.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v106.rbxmx`
(dossier `INSTALLERS_v106`). Jeu arrêté, Barre de commande, une ligne à la fois :
```lua
require(game.ServerStorage.INSTALLERS_v106.SettingsPlus_MAJ2)()      -- APRÈS SettingsPlus (v105)
require(game.ServerStorage.INSTALLERS_v106.StreakUI)()               -- fenêtre streak + correctifs
require(game.ServerStorage.INSTALLERS_v106.Multiplicateurs_MAJ5)()   -- APRÈS Multiplicateurs_MAJ4 (v105)
```
Vérifier sans rien changer : `("check")` à la fin. Retirer : `("uninstall")` (retirer les MAJ avant leur version d'avant).

| Installeur v106 | Scripts modifiés (et pourquoi) |
|---|---|
| SettingsPlus_MAJ2 | SettingsUI (lecteur de musique en UN cadre : la musique en cours est une liste, ◀◀ II ▶▶ + liste des styles à la place de SHUFFLE ; listes déroulantes en bouton 3D gris avec flèche ▼ ; ciel sans choix d'atmosphère : jour pour tous, nuit pour « Night » ; cliquer autour du panneau ne le ferme plus), SettingsConfig (un seul élément musique, plus d'atmosphère, « Off » sans emoji, nouveau réglage « Effect Amount » 10–200 %), time (sauvegarde de Effect Amount), PersonalEffects (particules qui apparaissent dans tout un volume DEVANT toi, plus haut, plus loin devant et derrière, plus grand quand tu dézoomes, rempli d'un coup après une téléportation ; mode léger en Low) |
| StreakUI | streak + Howtoplay + Settings Buttons (fenêtre au style des Settings avec les couleurs de la streak : titre, X rouge 3D, cartes, boutons 3D ; clic sur un jour réparé ; jour bloqué si pas de réponse du serveur → débloqué ; on peut fermer même avec des récompenses en attente), Streak system (+rewards) (la streak monte à minuit sans se reconnecter ; le jour du retour compte (1 au lieu de 0) ; ancienne streak envoyée pour la carte « streak perdue ») |
| Multiplicateurs_MAJ5 | Admin client (carte du haut du profil : points + bouton Robux dépensés de nouveau visibles ; favoris dans une liste fermée qu'on ouvre avec « ⭐ MES FAVORIS (n) » ; section ⚡ BOOSTS simple : total + une ligne par boost, et « ▼ Plus d'infos » pour l'historique, les abonnements et les paiements) |

---

## 📦 Paquet v105 (base : whole_game.rbxl) — fichier `INSTALLERS_v105.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v105.rbxmx`
(dossier `INSTALLERS_v105`). Jeu arrêté, Barre de commande, une ligne à la fois :
```lua
require(game.ServerStorage.INSTALLERS_v105.StageLabelFix)()          -- texte du stage : le bon numéro dès le chargement
require(game.ServerStorage.INSTALLERS_v105.RebirthSave)()            -- rebirth puis quitter tout de suite : bien sauvegardé
require(game.ServerStorage.INSTALLERS_v105.SettingsPlus)()           -- Settings : musique, ciel, effets, VIP Gold, auto perf
require(game.ServerStorage.INSTALLERS_v105.SkipButtonStyle)()        -- bouton SKIP de l'écran de chargement en style 3D
require(game.ServerStorage.INSTALLERS_v105.Multiplicateurs_MAJ4)()   -- APRÈS Multiplicateurs_MAJ3 (v104) : favoris + x total après le nom
```
Vérifier sans rien changer : même ligne avec `("check")` à la fin. Retirer : `("uninstall")`.

⚠️ Sécurité : un script caché (backdoor) est dans `ReplicatedStorage > AdminAbuse_Skies > Anime Sky > BloomDefect > ExtraData > Shifter > PoseLink`.
Il charge un module externe (`require(139590959377658)`). Supprime-le :
```lua
game.ReplicatedStorage.AdminAbuse_Skies["Anime Sky"].BloomDefect.ExtraData:Destroy()
```

| Installeur v105 | Scripts modifiés (et pourquoi) | Créés |
|---|---|---|
| StageLabelFix | StarterGui > # Stage > … > update stage (lit aussi l'attribut StageNow posé par le serveur au chargement → plus « Stage » sans numéro) | — |
| RebirthSave | time (le rebirth est appliqué tout de suite par le serveur, sans attendre un 2e message du client ; le message du client qui suit est ignoré), rebirth server system (joueur parti pendant la sauvegarde du rebirth → le rebirth du jour lui est rendu) | — |
| SettingsPlus | SettingsConfig (Audio : style + lecteur ; Display : Sky, Atmosphere, Falling Effects ; Points Style sans « Noob's Friend », icône VIP), SettingsUI (listes déroulantes style Feedback amélioré, lecteur de musique, ciel/atmosphère, clic VIP Gold sans VIP → offre VIP, auto performance réécrite), music (pause, avancer, suivante/précédente, choix de la musique et du dossier, plus de boucle à chaque image), make pop th add (`_G.ShowVIPOffer`), time (4 nouveaux réglages sauvegardés + type « texte ») | SettingsExtras (ModuleScript), PersonalEffects (LocalScript) |
| SkipButtonStyle | Loading screen (bouton SKIP : face en dégradé vert + socle, comme les boutons des Settings) | — |
| Multiplicateurs_MAJ4 | Admin client (favoris = section de 👤 PLAYER PROFILE, plus de bouton séparé ; multiplicateur total écrit après le nom comme au-dessus de la tête, plus en badge) | — |

---

## 📦 Paquet v104 (base : whole_game.rbxl) — fichier `INSTALLERS_v104.rbxmx`
Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v104.rbxmx`
(dossier `INSTALLERS_v104`, à côté de l'ancien `INSTALLERS_v102`). Chaque nouveau paquet a un nouveau numéro. Jeu arrêté, Barre de commande, une ligne à la fois :
```lua
require(game.ServerStorage.INSTALLERS_v104.Multiplicateurs_MAJ3)()   -- section Multiplicateurs v3 + carte BOOSTS du profil + ⭐ favoris
require(game.ServerStorage.INSTALLERS_v104.BanReplay_MAJ7)()         -- replays : enregistrer un joueur d'un AUTRE serveur
require(game.ServerStorage.INSTALLERS_v104.ChatNotifFix)()           -- messages d'achat dans le chat : plus de doublons
require(game.ServerStorage.INSTALLERS_v104.ChatLag_MAJ2)()           -- lag mobile en envoyant un message + sonde admin
```
Vérifier sans rien changer : même ligne avec `("check")` à la fin. Retirer : `("uninstall")`.

| Installeur v104 | Scripts modifiés (et pourquoi) | Créés |
|---|---|---|
| Multiplicateurs_MAJ3 | MultiplierRegistry (abonnements enregistrés avec leur date de fin → filtre « Abonnement » réparé, plus de faux « retiré », migration 1 fois des anciens abonnements, action `profile`), TimedPasses (envoie les dates d'abonnement au registre), Admin client (Bloc 18 refait : onglets Résumé / Liste / 🔁 Abos / Récents / VIP, clic sur une ligne = profil ; badges des boosts permanents / abonnements dans la carte du haut du profil (photo + nom) ; carte « ⚡ BOOSTS PERMANENTS & ABONNEMENTS » + bouton ⭐ dans le profil ; écran ⭐ FAVORIS) | AdminFavorites (Script) |
| BanReplay_MAJ7 | BanReplay (ordre « enregistrer / sauver / arrêter / liste » envoyé aux autres serveurs par MessagingService ; sauvegarde auto à la fin des 10 min ou au départ du joueur), Admin client (Bloc 19 : recherche pseudo / ID dans « ➕ Enregistrer », section 🌍 Autres serveurs dans « 🔴 En cours ») | — |
| ChatNotifFix | notif chat (identifiant unique par annonce, abonnement MessagingService protégé contre le double abonnement), suite notif chat (n'affiche jamais 2 fois la même annonce) | — |
| ChatLag_MAJ2 | GlowEngine (les 22 glows ne se reconstruisent plus quand le clavier du téléphone s'ouvre / se ferme ; vrai changement d'écran = 1 reconstruction après 0,4 s) | ChatLagProbe (LocalScript, admins seulement : mesure le lag dans la console F9) |

---

## 📦 Paquet v102 (base : actual_version100.rbxl)

## Mise en place
1. Studio ▸ clic droit sur **ServerStorage** ▸ *Insert from File…* ▸ `INSTALLERS_v102.rbxmx`
   (dossier `INSTALLERS_v102` : des ModuleScripts qui ne tournent JAMAIS en jeu).
2. Arrête le test (Stop). Affichage ▸ **Barre de commande**.
3. Pour chaque ligne : d'abord avec `("check")` (ne change rien), puis sans.
4. Teste en Play, puis en serveur privé, **puis publie**.

## ⚠️ Ordre conseillé (copie-colle une ligne à la fois)
```lua
require(game.ServerStorage.INSTALLERS_v102.Multiplicateurs_MAJ2)()   -- SEULEMENT si tu as installé Multiplicateurs v1 (le 1er paquet)
require(game.ServerStorage.INSTALLERS_v102.AdminDataStoreGuard)()
require(game.ServerStorage.INSTALLERS_v102.PointsSafety)()
require(game.ServerStorage.INSTALLERS_v102.PvPWeaponFix)()
require(game.ServerStorage.INSTALLERS_v102.LockAimBillboards)()      -- nécessite LockAim
require(game.ServerStorage.INSTALLERS_v102.UGCTiles)()
require(game.ServerStorage.INSTALLERS_v102.BanReplay)()
require(game.ServerStorage.INSTALLERS_v102.AFKPowerSaver)()
require(game.ServerStorage.INSTALLERS_v102.AFKPowerSaver_MAJ2)()     -- seulement si le mode AFK v1 est déjà installé
require(game.ServerStorage.INSTALLERS_v102.AFKPowerSaver_MAJ3)()     -- après MAJ2 : v2 → v3
require(game.ServerStorage.INSTALLERS_v102.SubscriptionPopup)()      -- après TimedPass, boutons « Subsciption » ajoutés dans le shop
require(game.ServerStorage.INSTALLERS_v102.LivePrices)()             -- prix exacts du joueur sur tous les boutons d'achat
require(game.ServerStorage.INSTALLERS_v102.PlusPrices)()             -- après LivePrices : prix réduits Roblox Plus (GetProductInfoAsync)
require(game.ServerStorage.INSTALLERS_v102.TimedPass_MAJ2)()         -- ID des produits Subsciption + jamais cumulé avec le pass (acheté/offert)
require(game.ServerStorage.INSTALLERS_v102.TimedPass_MAJ3)()         -- après MAJ2 : ID x5/x10 imposés + nom/prix vérifiés dans la console
require(game.ServerStorage.INSTALLERS_v102.LivePrices_MAJ2)()        -- après PlusPrices : réduction Roblox Plus vraiment affichée partout
require(game.ServerStorage.INSTALLERS_v102.SubscriptionPopup_MAJ4)() -- icônes du jeu à la place des emojis
require(game.ServerStorage.INSTALLERS_v102.BanReplay_MAJ2)()         -- après BanReplay : recherche par joueur / période
require(game.ServerStorage.INSTALLERS_v102.GiftSubscription)()       -- après TimedPass : offrir un abonnement (section SUBSCRIPTION)
require(game.ServerStorage.INSTALLERS_v102.LivePrices_MAJ3)()        -- après LivePrices_MAJ2 : version allégée
require(game.ServerStorage.INSTALLERS_v102.SubscriptionPopup_MAJ5)() -- après MAJ4 : carte verte « active », lignes repliables, AFK / +
require(game.ServerStorage.INSTALLERS_v102.SubscriptionPopup_MAJ6)() -- après MAJ5 + GiftSubscription : « MY SUBSCRIPTION », liste descendue, badge SUB sur le profil
require(game.ServerStorage.INSTALLERS_v102.SubscriptionPopup_MAJ7)() -- après MAJ6 : carte orange « ends soon », carte rouge « ended » + historique + RESUBSCRIBE
require(game.ServerStorage.INSTALLERS_v102.GiftSubscription_MAJ2)()  -- après GiftSubscription : nom clair « x5 Boost Points Subscription »
require(game.ServerStorage.INSTALLERS_v102.SubscriptionIcon)()       -- icône ticket (cadeaux + fenêtre), titre plus gros
require(game.ServerStorage.INSTALLERS_v102.SubscriptionIcon_MAJ2)()  -- icône à gauche, titre sur 1 ligne sans MONTHLY, VIP plus gros dans les cadeaux
require(game.ServerStorage.INSTALLERS_v102.SubscriptionIcon_MAJ3)()  -- titre qui ne passe plus sous le X, en-tête aligné, liste remontée
require(game.ServerStorage.INSTALLERS_v102.FinalAudit)()             -- audit avant publication (exploits points + quotas)
require(game.ServerStorage.INSTALLERS_v102.JetPackGuard)()           -- jetpack : anti-spam / anti-lag
require(game.ServerStorage.INSTALLERS_v102.GiftStyle)()              -- menu Gift : look Settings (SETTINGS_STYLE = false pour revenir)
require(game.ServerStorage.INSTALLERS_v102.JetpackSafety)()          -- jetpack : plus de vol fantôme au TP PvP + boutons mobiles = vrai tap
require(game.ServerStorage.INSTALLERS_v102.JetpackSafety_MAJ2)()     -- saut bloqué après le TP PvP (touches du jetpack restées branchées)
require(game.ServerStorage.INSTALLERS_v102.BanReplay_MAJ3)()         -- replays : map chargée autour du joueur + vrai avatar
require(game.ServerStorage.INSTALLERS_v102.BanReplay_MAJ4)()         -- replays : map chargée par le serveur (point de chargement) + avatar via ReplicatedStorage
require(game.ServerStorage.INSTALLERS_v102.BanReplay_MAJ5)()         -- replays : fin du clignotement + vue libre par défaut
require(game.ServerStorage.INSTALLERS_v102.BanReplay_MAJ6)()         -- replays : vue libre qui se tourne de nouveau
require(game.ServerStorage.INSTALLERS_v102.NouveauxPrix)()           -- prix écrits dans le jeu : abonnements 1199/2399, x2 + VIP 499, cadeau VIP 499
require(game.ServerStorage.INSTALLERS_v102.ChatLagFix)()             -- chat : plus de mini freeze à l'envoi d'un message
require(game.ServerStorage.INSTALLERS_v102.TimedPass)()
require(game.ServerStorage.INSTALLERS_v102.PerfFix)()                -- après LockAimBillboards et Multiplicateurs (v2)
```
Déjà installés avec le 1er paquet : `CheckpointFix`, `LockAim`, `Multiplicateurs` (relancer = « déjà installé »).
Pour retirer : même ligne avec `("uninstall")`, **dans l'ordre inverse** de l'installation.

## Ce que chaque installeur modifie
| Installeur | Scripts modifiés | Créés |
|---|---|---|
| CheckpointFix | checkpoints system, Admin server | — |
| LockAim | WeaponController | — |
| LockAimBillboards | WeaponController | — |
| Multiplicateurs (v2) | Admin client | MultiplierRegistry |
| Multiplicateurs_MAJ2 | Admin client + MultiplierRegistry (v1 → v2) | — |
| AdminDataStoreGuard | AdminRobuxSpender, PLAYER UGC STATS, Admin server | — |
| PerfFix | WeaponController (visée lock), MultiplierRegistry | — |
| PointsSafety | time, Z New Process receip handler…, Admin server | PointsSafety (ModuleScript) |
| PvPWeaponFix | tp1v1 new gestion | — |
| UGCTiles | Admin client, Admin server, ugc redeems admin log | — |
| BanReplay | anti fly/tp server, Admin client | BanReplay, ReplayCamStream |
| AFKPowerSaver | — | AFKPowerSaver (LocalScript, v2) |
| AFKPowerSaver_MAJ2 | AFKPowerSaver v1 → v2 (écran épuré, pièces +X, reprise après rechargement AFK) | — |
| AFKPowerSaver_MAJ3 | AFKPowerSaver v2 → v3 (clignotement, pièces +X qui restent 2,6 s, séparateur 1,775,264) | — |
| SubscriptionPopup | TimedPassClient (plus de fenêtre de choix sur les boutons permanents) ; boutons Subsciption : scripts d'achat copiés désactivés + prix | SubscriptionPopup (LocalScript) |
| LivePrices | offers on screen (prix exact) ; scripts « reduction 10% plus » / « reduc text » désactivés + attributs LivePriceId sur les TextLabel de prix | LivePrices (LocalScript) |
| PlusPrices | LivePrices, SubscriptionPopup, offers on screen, GiftingClient, HalloweenEvent_Client, ChristmasEvent_Client : GetProductInfo → GetProductInfoAsync | — |
| TimedPass_MAJ2 | TimedPasses (ID produits 3738659058 / 3738659296 si encore à 0, possession du pass inconnue = abonnement à 0, réessais) | — |
| TimedPass_MAJ3 | TimedPasses (ID 3738659058 / 3738659296 imposés, nom + prix affichés au démarrage) | — |
| LivePrices_MAJ2 | LivePrices (table « faible » qui perdait les boutons → corrigée, prix ré-appliqué toutes les 2 s, ligne console par bouton) ; offers on screen, SubscriptionPopup, GiftingClient, HalloweenEvent_Client, ChristmasEvent_Client : prix via PlusPrice | PlusPrice (ModuleScript, ReplicatedStorage) |
| SubscriptionPopup_MAJ4 | SubscriptionPopup (icônes du jeu au lieu des emojis) | — |
| LivePrices_MAJ3 | LivePrices (1 seul écouteur, plus de re-scan du PlayerGui, 1 ligne console par produit) | — |
| SubscriptionPopup_MAJ5 | SubscriptionPopup (carte verte cliquable si actif, lignes repliables, AFK en texte, « + ») | — |
| SubscriptionPopup_MAJ6 | SubscriptionPopup (fiche « MY SUBSCRIPTION » : paiements, date de fin, +1 mois ; liste descendue), TimedPasses (historique des paiements, 15 max), GIFT system (nom de l'expéditeur), PlayerProfileHover (badge SUB x5 / x10), PUBLIC PROFILE (fin d'abonnement, lecture seule) | — |
| SubscriptionPopup_MAJ7 | SubscriptionPopup (carte orange s'il reste < 3 jours, carte rouge « ended » pour un ancien abonné → historique + RESUBSCRIBE) | — |
| GiftSubscription_MAJ2 | GIFT_CONFIG (noms « x5 / x10 Boost Points Subscription » + texte gris), GiftingClient (cartes « x5 Subscription », titre de confirmation à taille auto) | — |
| SubscriptionIcon | GIFT_CONFIG (icône de la catégorie SUBSCRIPTION + ratio), SubscriptionPopup (icône en haut à droite, titre plus gros, petit texte du haut caché) | — |
| SubscriptionIcon_MAJ2 | SubscriptionPopup (icône à gauche, titre 1 ligne sans « MONTHLY »), GIFT_CONFIG (ICON_SCALE : VIP ×1.2), GiftingClient (makeIcon applique ICON_SCALE, reste centrée) | — |
| SubscriptionIcon_MAJ3 | SubscriptionPopup (taille du titre calculée pour s'arrêter avant le X, icône/titre/X alignés, liste remontée à 62 px) | — |
| FinalAudit | GIFT_CONFIG (cadeau abonnement → nouveaux produits 3738803826 / 3738803524 + garde), time (Give10K ignoré, verrou quêtes 10K), DAILY TOOLs (claim en double), Server Try UGC (anti-spam/lag), tuto first join (quota DataStore) | — |
| JetPackGuard | JetPack (anti-spam des 3 remotes, effet seulement avec le jetpack en main, un seul son de boucle par joueur, BoostLoopStop ne coupe plus les sons des autres) | — |
| GiftStyle | GiftingClient (palette bleu nuit du menu Settings, contours adoucis, boutons 3D, petits textes en BuilderSans ; disposition identique ; interrupteur `SETTINGS_STYLE` en haut du script) | — |
| JetpackSafety | 2× jetpack gestion (FLY/BOOST = vrai tap, UP/DOWN doivent commencer sur le bouton) + nouveau LocalScript StarterPlayerScripts/JetpackSafety (retire les forces de vol restées quand le jetpack est retiré sans nettoyage) | — |
| JetpackSafety_MAJ2 | JetpackSafety (débranche les touches Espace/F/E/Q du jetpack restées actives, rend le bouton saut mobile) + 2× jetpack gestion (marque le bouton saut qu'il cache) | JetpackSafety |
| BanReplay_MAJ3 | BanReplay (type de corps R6/R15 enregistré, avatar fabriqué du même type avec 2 essais par méthode, blocky par défaut en dernier recours, copiable, gardé 300 s) + Admin client (streaming de la map autour du joueur du replay, perso blocky R6 qui imite en attendant / si l'avatar échoue, animations rechargées sur le nouveau corps) | BanReplay, BanReplay_MAJ2 |
| BanReplay_MAJ4 | BanReplay (2e point de chargement AddReplicationFocus qui suit le replay, réservé aux admins, retiré auto ; avatars dans ReplicatedStorage/BanReplayRigs) + Admin client (pilote le point de chargement, attend le sol au départ, caméra reprise chaque image) | BanReplay_MAJ3 |
| BanReplay_MAJ5 | Admin client (attribut KeepScriptable pendant le replay pour que WeaponDeathWatchdog ne reprenne plus la caméra, rendu en priorité Last, vue libre par défaut, vue suivie retirée) | BanReplay_MAJ4 |
| BanReplay_MAJ6 | Admin client (rotation de la vue libre calculée à la main : clic droit, clic gauche dans le décor ou doigt + glisser) | BanReplay_MAJ5 |
| NouveauxPrix | GIFT_CONFIG (cadeau x2 399→499, cadeau VIP 349→499, cadeaux abonnement 1599/3199→1199/2399), ProductCatalog (x2, VIP et leurs cadeaux → 499, pour les stats), SubscriptionPopup (prix de secours 1199/2399) | — |
| ChatLagFix | chat configuration (tag VIP/Owner : plus de requête internet GetNameFromUserIdAsync à chaque message) | — |
| BanReplay_MAJ2 | BanReplay (action « search »), Admin client (barre de recherche + périodes) | — |
| GiftSubscription | GIFT_CONFIG (catégorie + 2 items à ID 0), GIFT system (livraison + contrôles), GiftingClient (écran SUBSCRIPTION), TimedPasses (_G.TimedPassGift) | — |
| TimedPass | Z New Process receip handler…, les 2 boutons x5/x10 du shop | TimedPasses, TimedPassClient |

Chaque ajout est marqué dans le code (`[PtsSafe v1]`, `[PvPDupFix v1]`, …) → Ctrl+Shift+F.

## Réglages à faire
- **TimedPass** : crée 2 Developer Products (« x5 Points — 30 days » 1599 R$, « x10 Points — 30 days » 3199 R$)
  et colle leurs ID dans `ServerScriptService ▸ TimedPasses ▸ CONFIG.PRODUCTS`. Tant que c'est 0 : rien ne change.
- **GiftSubscription** : crée 2 NOUVEAUX Developer Products (« Gift Subscription x5 — 30 days »,
  « Gift Subscription x10 — 30 days », même prix que tes abonnements) et colle leurs ID dans
  `ReplicatedStorage ▸ GIFT_CONFIG` (lignes `kind = "subscription"`). Tant que c'est 0 : section cachée.
- **PointsSafety** : `PtsSafe.USE_V1_FALLBACK = true`. Mets `false` seulement si tu étais passé de
  PlayerData_v1 à v2 EXPRÈS pour remettre tout le monde à zéro.

## Garanties du moteur (`_Core`)
- Tout ou rien : un seul repère introuvable / en double → aucun script touché, message clair.
- Copie d'origine de chaque script modifié : `ServerStorage ▸ BACKUP_<nom>_v<version>`.
- Relançable, désinstallable (retire uniquement ce qui a été ajouté).

## Vérifications faites avant livraison (sur la v100)
- chaque installeur seul : repères uniques, syntaxe Luau valide, aucune variable non définie,
  désinstallation = script d'origine à l'octet près ;
- tous les installeurs ENSEMBLE (installation neuve, ET cas « v1 déjà installé → MAJ2 → le reste »),
  puis désinstallés à l'envers : tout revient à l'identique.
- ⚠️ Rien n'a pu être exécuté dans Roblox : teste en Play / serveur privé avant de publier.

`build.py` refait toutes ces vérifications et régénère le `.rbxmx`.
