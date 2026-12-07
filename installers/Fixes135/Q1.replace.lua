	-- [Fixes135] le dégradé colore AUSSI le texte du bouton (le X blanc devenait rouge sur rouge) :
	--   le texte passe dans une étiquette à part, au-dessus, qui garde sa vraie couleur
	if btn:IsA("TextButton") and btn.Text ~= "" then
		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Font = btn.Font
		lbl.Text = btn.Text
		lbl.TextSize = btn.TextSize
		lbl.TextColor3 = btn.TextColor3
		lbl.ZIndex = btn.ZIndex + 1
		lbl.Parent = btn
		btn.Text = ""
	end
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90