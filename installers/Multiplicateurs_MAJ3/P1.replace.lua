	quickBtn(6, "🧹 Clear test log", Color3.fromRGB(90, 90, 110), C.BORDER_BRIGHT,
		function() adminEvent:FireServer("clearflytestlog", uname); toast("Cleared test log", true) end)
	-- ⚡ [MultiReg v3] boosts dans la carte du haut (photo + nom), carte « BOOSTS PERMANENTS & ABONNEMENTS », bouton ⭐ favori
	if economy.ProfileExtras then
		local okX, errX = pcall(economy.ProfileExtras, body, profile, hc)
		if not okX then warn("[Profil] carte boosts : " .. tostring(errX)) end
	end
end
