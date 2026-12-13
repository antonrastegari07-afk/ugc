	local function scrollToMe(b)
		local me = LocalPlayer and LocalPlayer.UserId
		for _, E in ipairs(b.view.entries) do
