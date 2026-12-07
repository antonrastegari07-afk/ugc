	table.clear(hiddenParts)
end)
refresh()

-- [Fixes120] 🧹 PANNEAUX DE CONTRÔLES EN DOUBLE : quand une arme disparaît SANS être rangée
--   (arme retirée par le serveur, changement d'armes en arène…), son panneau (munitions + touches)
--   restait à l'écran et s'empilait avec les autres. Maintenant : dès qu'un panneau d'arme apparaît,
--   on surveille SON arme ; si elle quitte la main du perso, le panneau est supprimé.
--   OPTIMISÉ : aucune boucle, juste un événement par panneau (débranché avec lui).
do
	local pg = player:WaitForChild("PlayerGui")
	local function watchHud(g)
		if g:GetAttribute("WeaponHud") ~= true then return end
		local ov = g:FindFirstChild("OwnerTool")
		local t = ov and ov.Value
		if not t then return end
		local conn
		local function check()
			if g.Parent and t.Parent ~= player.Character then
				if conn then conn:Disconnect() end
				g:Destroy()
			end
		end
		conn = t.AncestryChanged:Connect(check)
		g.Destroying:Once(function() if conn then conn:Disconnect() end end)
		task.defer(check)
	end
	for _, g in ipairs(pg:GetChildren()) do watchHud(g) end
	pg.ChildAdded:Connect(watchHud)
end
