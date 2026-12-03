		local oldType, oldCF, oldFov = cam.CameraType, cam.CFrame, cam.FieldOfView
		--  [BanReplay v5] LA cause du clignotement : WeaponDeathWatchdog remet la caméra
		--  en Custom 0,35 s après chaque passage en Scriptable quand tu n'as pas d'arme
		--  en main ; le replay la reprenait → la vue sautait entre TON perso et le replay
		--  une image sur deux (flash, assombrissement, modèles qui « battent »).
		--  Cet attribut est prévu par le gardien pour les cinématiques / spectates.
		local oldKeep = cam:GetAttribute("KeepScriptable")
		cam:SetAttribute("KeepScriptable", true)
