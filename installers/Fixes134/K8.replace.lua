-- [Fixes134] 🔘 boutons 3D de Settings (socle + dégradé, ils s'enfoncent au clic).
--   Plus de survol qui change la couleur : comme dans Settings.
local close3D  = make3D(closeBtn, S3D.red)
local notify3D = make3D(notifyBtn, S3D.green)
local opt3D    = make3D(optBtn, S3D.grey)
