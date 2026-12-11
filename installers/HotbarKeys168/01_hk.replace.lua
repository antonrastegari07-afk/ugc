-- [HotbarKeys168] chiffres 1-0 seulement quand tu joues au clavier / à la souris (pas au doigt, pas à la manette) ;
--   à la manette : badges LB / RB (L1 / R1 sur PlayStation) de chaque côté de la barre = arme précédente / suivante.
--   Tout est mis à jour par événements (changement d'appareil, refresh de la barre) : aucune boucle.
local HK = { left = nil, right = nil }
local function hkLast() return UserInputService:GetLastInputType().Name end
function HK.isKeys()
	if not UserInputService.KeyboardEnabled then return false end
	local n = hkLast()
	return n:sub(1, 7) ~= "Gamepad" and n ~= "Touch"
end
function HK.update()
	local keys = CONFIG.SHOW_NUMBERS and HK.isKeys()
	for i, ui in ipairs(hotSlots) do
		local v = keys and i <= 10
		if ui.number.Visible ~= v then ui.number.Visible = v end
	end
	local pad = hkLast():sub(1, 7) == "Gamepad" and hotbarFrame ~= nil and hotbarFrame.Size.X.Offset > 0
	if HK.left and HK.left.Parent then HK.left.Visible = pad end
	if HK.right and HK.right.Parent then HK.right.Visible = pad end
end
function HK.build(parent, size)
	local s = math.floor(size * 0.62)
	local function badge(code, txt, ax, sx, off)
		local f = new("Frame", {
			Name = "PadHint_" .. txt,
			AnchorPoint = Vector2.new(ax, 0.5),
			Position = UDim2.new(sx, off, 0.5, 0),
			Size = UDim2.fromOffset(s, s),
			BackgroundColor3 = Color3.fromRGB(18, 18, 22),
			BackgroundTransparency = 0.2,
			Visible = false,
		}, parent)
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
		new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.45, Thickness = 1.5 }, f)
		local img = ""
		pcall(function() img = UserInputService:GetImageForKeyCode(code) end)   -- icône Xbox / PlayStation du bon appareil
		if type(img) == "string" and img ~= "" then
			new("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8), ScaleType = Enum.ScaleType.Fit, Image = img }, f)
		else
			new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = CONFIG.FONT, TextScaled = true,
				TextColor3 = Color3.new(1, 1, 1), Text = txt }, f)
		end
		return f
	end
	HK.left  = badge(Enum.KeyCode.ButtonL1, "LB", 1, 0, -8)   -- arme précédente (CombatSettings.Gamepad.PrevWeapon)
	HK.right = badge(Enum.KeyCode.ButtonR1, "RB", 0, 1, 8)    -- arme suivante  (CombatSettings.Gamepad.NextWeapon)
end

local function createSlotUI(parent)