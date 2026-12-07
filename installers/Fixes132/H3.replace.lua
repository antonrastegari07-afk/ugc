-- [Fixes132] pas d'inventaire pendant l'écran de chargement : on le redessine quand il se termine
task.spawn(function()
	local pg = player:WaitForChild("PlayerGui")
	local function upd() if refreshUI then refreshUI() end end
	pg.ChildRemoved:Connect(function(c) if c.Name == "LoadingScreen" then upd() end end)
	pg:GetAttributeChangedSignal("LoaderRevealed"):Connect(upd)
end)

refreshUI = function()
	if not screenGui then return end
	local pgL = player:FindFirstChildOfClass("PlayerGui")
	local loading = pgL ~= nil and pgL:FindFirstChild("LoadingScreen") ~= nil
		and pgL:GetAttribute("LoaderRevealed") ~= true
	root.Visible = coreWanted and not loading   -- [Fixes132]
