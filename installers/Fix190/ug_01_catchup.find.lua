if UGC_CONFIG.OnOrderChanged then
	UGC_CONFIG.OnOrderChanged(function()
		sortedItems = UGC_CONFIG.GetSortedItems()
		reorganizeGrid()
	end)
end
