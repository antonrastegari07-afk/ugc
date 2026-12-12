local function unequip()
	if cancelArmed then cancelArmed() end   -- [N181] marteau rangé / mort : le rebond armé en l'air est annulé
