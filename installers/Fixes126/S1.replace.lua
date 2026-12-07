	for _, item in ipairs(cat.items) do
		local fr
		if item.mobileOnly and not IS_TOUCH then   -- [Fixes126] ligne réservée au mobile → rien sur PC / console
		elseif item.type == "header" then
			smallHeader(body, item.text, nextOrder())