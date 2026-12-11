local last, kb, img = "Keyboard", true, ""
local UserInputService = { KeyboardEnabled = true }
function UserInputService:GetLastInputType() return { Name = last } end
function UserInputService:GetImageForKeyCode(c) return img end
UserInputService.KeyboardEnabled = kb
local Enum = { KeyCode = { ButtonL1 = "L1", ButtonR1 = "R1" }, ScaleType = { Fit = 1 } }
local Vector2 = { new = function(x, y) return { x, y } end }
local UDim2 = { new = function(...) return { ... } end, fromOffset = function(...) return { ... } end, fromScale = function(...) return { ... } end }
local UDim = { new = function(...) return { ... } end }
local Color3 = { fromRGB = function() return {} end, new = function() return {} end }
local CONFIG = { SHOW_NUMBERS = true, FONT = 1 }
local created = {}
local function new(class, props, parent)
	local o = { ClassName = class, Parent = parent, kids = {} }
	for k, v in pairs(props) do o[k] = v end
	if parent then table.insert(parent.kids, o) end
	table.insert(created, o); return o
end
local hotbarFrame = { Size = { X = { Offset = 120 } }, kids = {} }
local hotSlots = {}
for i = 1, 10 do hotSlots[i] = { number = { Visible = false } } end
--@@HK@@
local function kid(o, c) for _, k in ipairs(o.kids) do if k.ClassName == c then return k end end end
local fails = 0
local function check(c, m) if c then print("OK   " .. m) else fails += 1 print("FAIL " .. m) end end
HK.build(hotbarFrame, 60)
check(HK.left and HK.right and kid(HK.left, "TextLabel").Text == "LB" and kid(HK.right, "TextLabel").Text == "RB", "badges LB / RB créés (texte si pas d'icône)")
check(HK.left.AnchorPoint[1] == 1 and HK.right.AnchorPoint[1] == 0, "LB à gauche, RB à droite de la barre")
last = "Keyboard"; HK.update()
check(hotSlots[1].number.Visible and hotSlots[10].number.Visible and not HK.left.Visible, "PC clavier : chiffres visibles, pas de badges")
last = "MouseMovement"; HK.update()
check(hotSlots[3].number.Visible, "PC souris : chiffres visibles")
last = "Gamepad1"; HK.update()
check(not hotSlots[1].number.Visible and HK.left.Visible and HK.right.Visible, "manette : badges visibles, pas de chiffres")
hotbarFrame.Size.X.Offset = 0; HK.update()
check(not HK.left.Visible, "manette sans arme dans la barre : badges cachés")
hotbarFrame.Size.X.Offset = 120
last = "Touch"; HK.update()
check(not hotSlots[1].number.Visible and not HK.left.Visible, "doigt : ni chiffres ni badges")
UserInputService.KeyboardEnabled = false; last = "Keyboard"; HK.update()
check(not hotSlots[1].number.Visible, "appareil sans clavier : pas de chiffres")
img = "rbxasset://pad/L1.png"; local h2 = { Size = { X = { Offset = 60 } }, kids = {} }; HK.build(h2, 60)
check(kid(HK.left, "ImageLabel") and kid(HK.left, "ImageLabel").Image == img, "icône de la vraie manette si Roblox la donne")
print(fails == 0 and "TOUT OK" or ("ÉCHECS : " .. fails))
