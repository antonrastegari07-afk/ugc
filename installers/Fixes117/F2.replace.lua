	local s = fbState.sort
	-- [Fixes117] ⭐ « Favorites first » : les feedbacks en favori d'abord, puis du plus récent au plus ancien
	local favOf = {}
	if s == "fav" and FAV.fid then
		for _, e in ipairs(out) do
			local okF, fid = pcall(FAV.fid, e)
			favOf[e] = okF and fid ~= nil and FAV.map[fid] ~= nil
		end
	end
	table.sort(out, function(a, b)
		if s == "fav" and (favOf[a] == true) ~= (favOf[b] == true) then return favOf[a] == true end
