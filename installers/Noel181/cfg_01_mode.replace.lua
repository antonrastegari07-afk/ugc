
-- 🦘 [N181] REBOND LANCÉ EN L'AIR (remplace AirBounce dans Bounce) :
--   "Landing" = clic en l'air : l'animation joue tout de suite, le rebond part quand tu touches un VRAI sol
--   "Instant" = comme avant (v178) : le rebond part en plein vol (1 fois avant de retoucher le sol)
--   "Off"     = pas de clic en l'air
C.Bounce.AirBounceMode = "Landing"
C.Bounce.AirArmMax = 8                                 -- [N181] secondes max d'attente du sol (mode Landing) avant d'annuler

return C