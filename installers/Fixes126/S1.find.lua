	for _, item in ipairs(cat.items) do
		local fr
		if item.type == "header" then
			smallHeader(body, item.text, nextOrder())