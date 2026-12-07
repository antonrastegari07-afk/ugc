	local slideKeyHeld, slideTouch = false, nil -- 🆕 touche / bouton slide MAINTENU
	-- [Fixes137] pendant un slide, le bouton SLIDE devient un bouton SAUT
	local slideJumpInput = nil
	local slideJumpUsed = setmetatable({}, { __mode = "k" })
