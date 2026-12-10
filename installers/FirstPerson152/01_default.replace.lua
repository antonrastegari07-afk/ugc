-- [FirstPerson152] 👁️ VUE PvP PAR DÉFAUT = 1re PERSONNE, aussi sur MOBILE (demande v152).
--   ↩️ Pour revenir à l'ancien système (mobile en 3e personne lock par défaut) : mets false ci-dessous.
--   Les joueurs qui ont déjà CHOISI une vue (réglage sauvegardé 1 ou 2) gardent leur choix :
--   ça ne change que pour ceux qui n'ont jamais choisi (réglage 0 = « défaut de l'appareil »).
--   Console (manette) : inchangée (3e personne lock).
local MOBILE_FIRST_PERSON_DEFAULT = true
local mode = (IS_CONSOLE or (IS_MOBILE and not MOBILE_FIRST_PERSON_DEFAULT)) and "ThirdPersonLock" or "FirstPersonAim"