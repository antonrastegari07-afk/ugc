	-- [ShopLag186] avant : construit tout de suite (≈ 100 éléments), même caché. Le shop UGC en a un par
	-- item (~120) → ~12 000 éléments au chargement, puis encore 12 000 quand l'écran change de taille.
	-- Maintenant : construit quand le cadre est vraiment à l'écran, une fois. Hors PlayerGui : comme avant.
	local built, stale = false, false
	local inPG186 = frame:FindFirstAncestorOfClass("PlayerGui") ~= nil
	local function buildNow()
		built, stale = true, false
		build()
	end
	if not inPG186 or isReallyShown(frame) then buildNow() end
	if inPG186 then
		local stopWatch186 = watchVisibility(frame, function(shown)
			if shown and (not built or stale) then buildNow() end
		end)
		frame.Destroying:Connect(stopWatch186)
	end

	-- [GlowFix v1] reconstruction seulement sur un vrai changement d'écran (pas le clavier du chat)
	watchViewport(function()
		if not inPG186 or isReallyShown(frame) then buildNow() else stale = true end
	end, function() return frame.Parent ~= nil end) -- [ShopLag186] caché : refait à la prochaine ouverture
end
