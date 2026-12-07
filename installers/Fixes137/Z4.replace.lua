-- [Fixes137] 🛝→⬆️ le bouton SLIDE montre l'icône SAUT pendant un slide (il sert alors à sauter),
--   et tant qu'on tient ce saut. Après : icône slide. 0 boucle (attributs).
local slideIconBtns = setmetatable({}, { __mode = "k" })
local function refreshSlideIcon(btn)
	local img = btn:FindFirstChild("PvPHole"); if not img then return end
	local char = LP.Character
	local jumpMode = (char ~= nil and char:GetAttribute("WeaponSliding") == true) or btn:GetAttribute("SlideJump") == true
	img.Image = (jumpMode and ICONS.jump ~= "") and ICONS.jump or ICONS.slide
end
local charSlideConn
local function hookCharSlide(char)
	if charSlideConn then charSlideConn:Disconnect(); charSlideConn = nil end
	if char then
		charSlideConn = char:GetAttributeChangedSignal("WeaponSliding"):Connect(function()
			for b in pairs(slideIconBtns) do if b.Parent then refreshSlideIcon(b) end end
		end)
	end
	for b in pairs(slideIconBtns) do if b.Parent then refreshSlideIcon(b) end end
end
LP.CharacterAdded:Connect(hookCharSlide)
hookCharSlide(LP.Character)
local function watchSlideIcon(btn)
	if slideIconBtns[btn] then return end
	slideIconBtns[btn] = true
	btn:GetAttributeChangedSignal("SlideJump"):Connect(function() refreshSlideIcon(btn) end)
	refreshSlideIcon(btn)
end

local function adopt(btn, id)
