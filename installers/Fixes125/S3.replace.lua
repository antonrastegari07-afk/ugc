-- [Fixes125] ligne « bouton » : ferme les Settings (tes changements sont gardés) puis ouvre un écran
--            (item.run = nom d'une fonction _G, ex. l'éditeur des boutons PvP du mobile)
function XS.action(parent, item, order)
	local f = card(parent, order, 56)
	cardText(f, item, 112, true)
	local btn, _, slot = button3D(f, item.button or "EDIT", COL.blue, UDim2.fromOffset(98, 40), 17)
	slot.AnchorPoint = Vector2.new(1, 0.5); slot.Position = UDim2.new(1, 0, 0.5, 0)
	btn.Activated:Connect(function()
		if not loaded then return end
		local fn = item.run and _G[item.run]
		if type(fn) ~= "function" then return end
		if XS.closeForAction then XS.closeForAction() end
		task.delay(0.25, fn)
	end)
	return f
end

function XS.music(parent, item, order)