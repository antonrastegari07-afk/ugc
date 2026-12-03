local UI_NAMES = { JetpackUI = true, JetpackBoostGui = true, WindLinesGui = true }
--  [JetSafe v2] touches clavier/manette du jetpack. Si le jetpack est retiré
--  sans nettoyage, elles restent branchées : ESPACE / A partent dans le vide
--  → plus de saut du tout, même après la mort, jusqu'à quitter le jeu.
local ContextActionService = game:GetService("ContextActionService")
local JET_ACTIONS = { "JetpackToggle", "JetpackThrust", "JetpackDown", "JetpackBoost" }
