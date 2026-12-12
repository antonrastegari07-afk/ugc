	local armed = inAir and airMode() == "Landing"   -- [N181] clic en l'air : animation tout de suite, rebond à l'atterrissage
	if remote and not armed then remote:FireServer("Bounce", dir0 or Vector3.zero) end   -- [N181] armé : envoyé À L'ATTERRISSAGE
