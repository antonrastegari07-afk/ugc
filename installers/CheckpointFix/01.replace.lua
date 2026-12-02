local checkpointsLoaded = false

-- 🛡️ [CPFix v1] POSITION CONFIRMÉE
--   Bug corrigé : la progression était bien lue (ex. Checkpoint45) mais la téléportation
--   pouvait rater (checkpoint introuvable, perso remplacé, map pas prête…). Le joueur restait
--   au spawn, touchait le Checkpoint1 et sa sauvegarde était ÉCRASÉE par Checkpoint1.
--   Maintenant : tant que le serveur n'a pas VÉRIFIÉ que le joueur est bien sur sa
--   progression, un checkpoint plus BAS touché est ignoré (un plus haut compte toujours).
local CPFix = { confirmed = {}, refusedLog = {}, rescueAt = {}, MARGIN = 20 }
_G.CheckpointPositionConfirmed = CPFix.confirmed

-- ✅ EXPOSER LES TABLES POUR LE SYSTÈME DE NAVIGATION
