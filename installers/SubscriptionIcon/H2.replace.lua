new("UITextSizeConstraint", { MaxTextSize = 14 }, subHead)
subHead.Visible = false   -- [SubIcon v1] même info que la ligne du bas : retirée du haut
local headIcon = new("ImageLabel", { Image = "rbxassetid://109262510861419", BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -62, 0, 9),
	Size = UDim2.fromOffset(72, 48), ZIndex = 3 }, root)
new("UIAspectRatioConstraint", { AspectRatio = 1.5 }, headIcon)
