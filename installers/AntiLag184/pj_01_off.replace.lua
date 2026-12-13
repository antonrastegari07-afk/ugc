-- [AntiLag184] 🛡️ FAILLE FERMÉE : n'importe qui pouvait envoyer « PlayerJoined » en boucle → chaque envoi
--   créait une notification (cadre + photo + textes + animations) chez TOUS les autres joueurs, sans limite.
--   Un tricheur pouvait ainsi faire laguer / déconnecter tout le serveur. Plus aucun client ne s'en sert
--   (la notif « joined » vient du serveur, script « zone 1v1 ») : on écoute toujours, mais on ignore.
--   Aucune sanction (un vieux client qui l'envoie encore ne risque rien).
joinEvent.OnServerEvent:Connect(function() end)