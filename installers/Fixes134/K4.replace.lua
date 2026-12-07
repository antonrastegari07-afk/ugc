local HEAD_H = f(44, 50)  -- [Fixes134] (avant : 40 / 48) place pour les boutons 3D

--── Ligne du haut : titre · bouton vert · bouton carré · X ─────
-- [Fixes134] boutons 3D de Settings : un peu plus hauts (socle de 4 px compris)
local CLOSE_W = f(40, 44)
local BTN_H   = f(40, 46)
local SQ_W    = BTN_H
local GAP2    = f(6, 8)
-- Bouton vert un peu resserré sur mobile : c'est ce qui donne au titre la
-- place d'être vraiment gros sans se faire tronquer.
local NOTIF_W = f(104, 156)