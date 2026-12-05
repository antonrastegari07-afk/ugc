skipLabelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
skipLabelStroke.Parent = skipLabel

-- 🟩 [SkipStyle v1] Bouton 3D comme dans Settings : socle fixe + face qui s'enfonce
do
	local DEPTH = 4
	skipStroke.Enabled = false            -- pas de contour (comme les boutons Settings)
	skipLabelStroke.Enabled = false
	skipScale.Parent = skipHolder         -- le zoom du survol agrandit face + socle ensemble
	skipBtn.AnchorPoint = Vector2.new(0.5, 0)
	skipBtn.Position = UDim2.new(0.5, 0, 0, 0)
	skipBtn.Size = UDim2.new(1, 0, 1, -DEPTH)
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new(Color3.fromRGB(40, 185, 80), Color3.fromRGB(12, 115, 42))
	grad.Parent = skipBtn
	local edge = Instance.new("Frame")
	edge.Name = "SkipEdge"
	edge.AnchorPoint = Vector2.new(0.5, 0)
	edge.Position = UDim2.new(0.5, 0, 0, DEPTH)
	edge.Size = UDim2.new(1, 0, 1, -DEPTH)
	edge.BackgroundColor3 = SKIP_GREEN_DARK
	edge.BackgroundTransparency = 1
	edge.BorderSizePixel = 0
	edge.ZIndex = 1009
	edge.Parent = skipHolder
	local ec = Instance.new("UICorner")
	ec.CornerRadius = UDim.new(0, 10)
	ec.Parent = edge
	-- le socle apparaît / disparaît en même temps que la face
	skipBtn:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
		edge.BackgroundTransparency = skipBtn.BackgroundTransparency
	end)
	local function press(down)
		skipBtn.Position = UDim2.new(0.5, 0, 0, down and DEPTH or 0)
	end
	skipBtn.MouseButton1Down:Connect(function() press(true) end)
	skipBtn.MouseButton1Up:Connect(function() press(false) end)
	skipBtn.MouseLeave:Connect(function() press(false) end)
	skipBtn.InputEnded:Connect(function() press(false) end)
end
