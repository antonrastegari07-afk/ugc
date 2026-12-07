-- [Fixes132] FPS / ping : jamais pendant l'écran de chargement (il apparaît quand le chargement se termine)
do
	local perfWanted = false
	local function applyPerfHud()
		local loading = playerGui:FindFirstChild("LoadingScreen") ~= nil
			and playerGui:GetAttribute("LoaderRevealed") ~= true
		hud.Enabled = perfWanted and not loading
	end
	appliers.SettingPerfStats = function(v) perfWanted = (v == true); applyPerfHud() end
	playerGui.ChildRemoved:Connect(function(c) if c.Name == "LoadingScreen" then applyPerfHud() end end)
	playerGui:GetAttributeChangedSignal("LoaderRevealed"):Connect(applyPerfHud)
end
