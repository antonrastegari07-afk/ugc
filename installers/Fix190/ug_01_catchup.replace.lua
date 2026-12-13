if UGC_CONFIG.OnOrderChanged then
	UGC_CONFIG.OnOrderChanged(function()
		sortedItems = UGC_CONFIG.GetSortedItems()
		reorganizeGrid()
	end)
end

-- [Fix190] RATTRAPAGE : depuis la v189, les cartes du shop sont construites sur plusieurs images.
--   Pendant ce temps, l'ordre choisi dans le panel admin, les badges NEW ou l'ouverture du shop
--   pouvaient arriver AVANT que leurs écoutes existent (juste au-dessus) → ils étaient ratés et le shop
--   restait dans l'ordre par défaut. Maintenant on relit tout une fois, ici, les écoutes étant en place.
do
	-- ↕️ ordre de l'admin
	local before190 = sortedItems
	sortedItems = UGC_CONFIG.GetSortedItems()
	local changed190 = #before190 ~= #sortedItems
	if not changed190 then
		for i190, it190 in ipairs(sortedItems) do
			if tostring(it190.AssetId) ~= tostring(before190[i190].AssetId) then changed190 = true break end
		end
	end
	-- 🆕 badges NEW
	if UGC_CONFIG.IsNew then
		for _, ugc in ipairs(UGC_CONFIG.Items) do
			local b = newBadges[ugc.ButtonName]
			if b and b.Parent then b.Visible = UGC_CONFIG.IsNew(ugc) == true end
		end
	end
	-- 🛒 shop ouvert pendant la construction : même chose qu'à une ouverture normale
	if ShopFrame.Visible and not gridApplied then
		if _G.OffersLockCategory then
			_G.OffersLockCategory("points", POINTS_OFFER_DISPLAY_TIME)
		end
		fetchLikesDataOnce()
		if applyInitialGrid() then gridApplied = true else reorganizeGrid() end
		task.delay(0.15, function() if ShopFrame.Visible then selectFirstUGC() end end)
	elseif changed190 then
		reorganizeGrid()
	end
end
