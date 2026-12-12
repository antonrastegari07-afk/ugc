	BackgroundColor3 = Color3.fromRGB(8, 10, 20), ZIndex = 5 }, header)
-- [ChristmasUI173] cadre droit (pas arrondi), sans contour, qui s'efface en fondu à gauche et à droite
new("UIGradient", { Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.12),
	NumberSequenceKeypoint.new(0.8, 0.12), NumberSequenceKeypoint.new(1, 1) }) }, coinPill)