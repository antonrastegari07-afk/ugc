-- 🎫 [SubIcon v3] icône à gauche, titre sur UNE ligne qui s'arrête AVANT le bouton X.
--    Taille calculée nous-mêmes (TextScaled + texte en couleur débordait sous le X).
local head = title(root, { RichText = true, TextSize = 30, Position = UDim2.fromOffset(84, 8),
	Size = UDim2.new(1, -152, 0, 44), TextScaled = false, TextWrapped = false, ZIndex = 3 })
local HEAD_W = W - 152 - 4   -- largeur dispo (petite marge de sécurité)
local function fitHead()
	local plain = string.gsub(head.Text, "<[^>]->", "")
	local s = 30
	while s > 12 do
		local ok, b = pcall(function()
			return game:GetService("TextService"):GetTextSize(plain, s, head.Font, Vector2.new(10000, 1000))
		end)
		if not ok or b.X <= HEAD_W then break end
		s -= 1
	end
	head.TextSize = s
end
head:GetPropertyChangedSignal("Text"):Connect(fitHead)
