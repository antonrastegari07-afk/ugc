--════════════════════════════════════════════════════════════════════════════
-- ⏳ SUBSCRIPTION POPUP — fenêtre des boutons « Subsciption » du shop de points   [SubPopup v3]
--    📍 LocalScript dans StarterPlayer ▸ StarterPlayerScripts (créé par l'installeur)
--
--  • Clic sur le bouton Subsciption du x5 ou du x10 → fenêtre claire (style de ton UI Settings) :
--    titre, ce que ça fait, pourquoi le prendre, questions fréquentes dépliables, bouton d'achat.
--  • Prix lus chez Roblox (jamais un faux prix) ; achat = produit « 30 days » de TimedPasses.
--  • Les boutons x5 / x10 « permanents » achètent de nouveau DIRECTEMENT le pass permanent.
--  • Aucun envoi au serveur à part la lecture d'infos déjà existante (TimedPassInfo, limitée).
--  • x5 ou x10 ? 1) attribut « SubscriptionMult » du bouton (si tu l'ajoutes), 2) le cadre du shop
--    dans lequel le bouton est VISIBLE à l'écran, 3) le cadre parent (x5button / x10button).
--════════════════════════════════════════════════════════════════════════════
local Players           = game:GetService("Players")
local RS                = game:GetService("ReplicatedStorage")
local MPS               = game:GetService("MarketplaceService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local GuiService        = game:GetService("GuiService")

_G.SubscriptionPopupActive = true   -- les boutons permanents n'ouvrent plus l'ancienne fenêtre de choix

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local ROBUX     = utf8.char(0xE002)
local PERM_PASS = { [5] = 1893682680, [10] = 1891475116 }
local DEFAULT_PRICE = { sub = { [5] = 1599, [10] = 3199 }, perm = { [5] = 3999, [10] = 7999 } }

local okFX, FX = pcall(function() return require(RS:WaitForChild("MarketplaceServiceFX", 10)) end)
local Prompt = (okFX and FX) or MPS

--──────────────────────────────────────────────────────────────────────────
-- 🎨 STYLE (repris de ton UI Settings)
--──────────────────────────────────────────────────────────────────────────
local T = {
	Dark = Color3.fromRGB(14, 16, 22), PanelT = 0.3, White = Color3.fromRGB(240, 242, 247),
	Sub = Color3.fromRGB(150, 156, 170), FontFamily = "rbxasset://fonts/families/BuilderSans.json",
}
pcall(function()
	local C = require(RS:WaitForChild("SettingsConfig", 5))
	for k, v in pairs(C.Theme or {}) do T[k] = v end
end)
local F = {
	Heavy  = Font.new(T.FontFamily, Enum.FontWeight.ExtraBold),
	Bold   = Font.new(T.FontFamily, Enum.FontWeight.Bold),
	Medium = Font.new(T.FontFamily, Enum.FontWeight.Medium),
}
local GOLD = Color3.fromRGB(255, 210, 60)
local COL = {
	green = { Color3.fromRGB(40, 185, 80),  Color3.fromRGB(12, 115, 42), Color3.fromRGB(8, 65, 25) },
	red   = { Color3.fromRGB(245, 70, 65),  Color3.fromRGB(180, 25, 35), Color3.fromRGB(105, 12, 22) },
	grey  = { Color3.fromRGB(88, 94, 112),  Color3.fromRGB(50, 54, 68),  Color3.fromRGB(28, 30, 40) },
}
local IS_TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local W, H = 440, IS_TOUCH and 420 or 600

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function text(parent, props)
	local l = new("TextLabel", { BackgroundTransparency = 1, FontFace = F.Medium, TextColor3 = T.White, TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, parent)
	for k, v in pairs(props) do l[k] = v end
	return l
end
local function title(parent, props)
	local l = text(parent, { Font = Enum.Font.FredokaOne, TextColor3 = Color3.new(1, 1, 1), TextWrapped = false })
	for k, v in pairs(props) do l[k] = v end
	return l
end
-- bouton 3D (socle + face qui s'enfonce), comme dans Settings
local function button3D(parent, label, col, size, textSize)
	local depth = 4
	local slot = new("Frame", { Size = size, BackgroundTransparency = 1, ZIndex = 3 }, parent)
	local edge = new("Frame", { Size = UDim2.new(1, 0, 1, -depth), Position = UDim2.fromOffset(0, depth),
		BackgroundColor3 = col[3], BorderSizePixel = 0, ZIndex = 3 }, slot)
	corner(edge, 10)
	local btn = new("TextButton", { Size = UDim2.new(1, 0, 1, -depth), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 4 }, slot)
	corner(btn, 10)
	local grad = new("UIGradient", { Rotation = 90, Color = ColorSequence.new(col[1], col[2]) }, btn)
	local lbl = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = label,
		Font = Enum.Font.FredokaOne, TextSize = textSize or 18, TextColor3 = Color3.new(1, 1, 1), ZIndex = 5 }, btn)
	local function press(down) btn.Position = UDim2.fromOffset(0, down and depth or 0) end
	btn.MouseButton1Down:Connect(function() press(true) end)
	btn.MouseButton1Up:Connect(function() press(false) end)
	btn.MouseLeave:Connect(function() press(false) end)
	btn.Activated:Connect(function() task.delay(0.08, function() press(false) end) end)
	local function recolor(c) grad.Color = ColorSequence.new(c[1], c[2]) ; edge.BackgroundColor3 = c[3] end
	return btn, lbl, recolor
end

--──────────────────────────────────────────────────────────────────────────
-- 📡 INFOS (abonnement actif ? pass permanent ? produits configurés ?) + prix Roblox
--──────────────────────────────────────────────────────────────────────────
local infoFn = RS:WaitForChild("TimedPassInfo", 30)
local info, infoAt = nil, -1e9
local function getInfo(force)
	if not infoFn then return nil end
	if force or not info or os.clock() - infoAt > 15 then
		local ok, r = pcall(function() return infoFn:InvokeServer() end)
		if ok and type(r) == "table" then info, infoAt = r, os.clock() end
	end
	return info
end
local priceCache = {}
local function price(id, infoType)
	if not id or id == 0 then return nil end
	local k = tostring(id) .. tostring(infoType)
	if priceCache[k] then return priceCache[k] end
	local ok, pi = pcall(function() return MPS:GetProductInfo(id, infoType) end)
	local p = ok and pi and tonumber(pi.PriceInRobux) or nil
	if p then priceCache[k] = p end
	return p
end
local function left(exp, now)
	local s = math.max(0, (exp or 0) - (now or os.time()))
	local d, h = math.floor(s / 86400), math.floor((s % 86400) / 3600)
	if d > 0 then return string.format("%dd %dh", d, h) end
	return string.format("%dh %02dmin", h, math.floor((s % 3600) / 60))
end
local function state(mult)
	local inf = getInfo(false)
	local k = tostring(mult)
	local prod = inf and inf.products and inf.products[k]
	local st = {
		prod = prod, days = (prod and prod.days) or 30,
		perm = inf and inf.perm and inf.perm[k] == true,
		known = not (inf and inf.known) or inf.known[k] == true,   -- ancien serveur sans « known » → considéré connu
		active = tonumber(player:GetAttribute("TimedPassX" .. mult)) or (inf and inf.active and tonumber(inf.active[k])),
		now = os.time(),
	}
	st.subPrice = (prod and price(prod.id, Enum.InfoType.Product)) or DEFAULT_PRICE.sub[mult]
	st.permPrice = price(PERM_PASS[mult], Enum.InfoType.GamePass) or DEFAULT_PRICE.perm[mult]
	if st.active and st.active <= st.now then st.active = nil end
	return st
end

--──────────────────────────────────────────────────────────────────────────
-- 🖼️ FENÊTRE
--──────────────────────────────────────────────────────────────────────────
local gui = new("ScreenGui", { Name = "SubscriptionPopup", ResetOnSpawn = false, IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 60, Enabled = false }, playerGui)
local dim = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.5, Text = "", AutoButtonColor = false, Selectable = false }, gui)
local root = new("Frame", { Name = "Panel", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(W, H),
	BackgroundColor3 = T.Dark, BackgroundTransparency = 0, Active = true, ZIndex = 2 }, gui)
corner(root, 12)
local uiScale = new("UIScale", {}, root)

local function topY() return math.max(GuiService:GetGuiInset().Y, 36) end
local function openPos(opened) return UDim2.new(0.5, 0, opened and 0.5 or 0.56, topY() / 2) end
local function fit()
	local vp = gui.AbsoluteSize
	if vp.X < 2 or vp.Y < 2 then return end
	uiScale.Scale = math.clamp(math.min((vp.Y - topY() - 20) / H, vp.X * 0.9 / W, 1.1), 0.35, 1.3)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

-- en-tête
local head = title(root, { RichText = true, TextSize = 25, Position = UDim2.fromOffset(18, 8),
	Size = UDim2.new(1, -84, 0, 34), TextScaled = true, ZIndex = 3 })
new("UITextSizeConstraint", { MaxTextSize = 25 }, head)
local subHead = text(root, { TextSize = 14, TextScaled = true, TextColor3 = T.Sub, Position = UDim2.fromOffset(18, 42),
	Size = UDim2.new(1, -84, 0, 18), TextWrapped = false, ZIndex = 3 })
new("UITextSizeConstraint", { MaxTextSize = 14 }, subHead)
local closeBtn = button3D(root, "X", COL.red, UDim2.fromOffset(44, 46), 22)
closeBtn.Parent.AnchorPoint = Vector2.new(1, 0)
closeBtn.Parent.Position = UDim2.new(1, -12, 0, 8)

-- liste qui défile
local BOTTOM = 82
local list = new("ScrollingFrame", { Position = UDim2.fromOffset(14, 70), Size = UDim2.new(1, -28, 1, -(70 + BOTTOM)),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.new(1, 1, 1),
	ScrollBarImageTransparency = 0.6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 3 }, root)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, list)
new("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, list)

-- barre d'achat (fixe en bas)
local buyBtn, buyLbl, buyColor = button3D(root, "", COL.green, UDim2.new(1, -28, 0, 56), 22)
buyBtn.Parent.AnchorPoint = Vector2.new(0.5, 1)
buyBtn.Parent.Position = UDim2.new(0.5, 0, 1, -22)
local note = text(root, { TextSize = 12, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Center,
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, -28, 0, 16),
	TextWrapped = false, ZIndex = 3 })

local function sectionTitle(label, order)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = order }, list)
	text(f, { Text = label, FontFace = F.Heavy, TextSize = 12, TextColor3 = T.Sub, Size = UDim2.new(1, 0, 1, -5),
		TextYAlignment = Enum.TextYAlignment.Bottom, TextWrapped = false })
	new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.85, BorderSizePixel = 0 }, f)
end
local function infoRow(icon, main, sub, order, color)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, LayoutOrder = order }, list)
	corner(f, 10)
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
	text(f, { Text = icon, TextSize = 24, Size = UDim2.fromOffset(32, 32), TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false })
	local col = new("Frame", { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -42, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, f)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, col)
	text(col, { Text = main, RichText = true, FontFace = F.Bold, TextSize = 17, TextColor3 = color or T.White,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
	if sub then
		text(col, { Text = sub, RichText = true, TextSize = 14, TextColor3 = T.Sub, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	end
	return f
end
-- question dépliable (même principe que les sections « + » de Settings)
local function faq(q, a, order)
	local box = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.95, LayoutOrder = order, ClipsDescendants = true }, list)
	corner(box, 10)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, box)
	local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, AutoButtonColor = false,
		Text = "", LayoutOrder = 1 }, box)
	text(b, { Text = q, FontFace = F.Bold, TextSize = 16, Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -60, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
	local sign = title(b, { Text = "+", TextSize = 24, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.new(0, 40, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
	local ans = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Visible = false, LayoutOrder = 2 }, box)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12) }, ans)
	local al = text(ans, { Text = a, RichText = true, TextSize = 15, TextColor3 = T.Sub, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, TextTransparency = 1 })
	local open = false
	b.Activated:Connect(function()
		open = not open
		sign.Text = open and "-" or "+"
		ans.Visible = open
		box.BackgroundTransparency = open and 0.92 or 0.95
		if open then al.TextTransparency = 1 ; tween(al, 0.25, { TextTransparency = 0 }) end
	end)
	b.MouseEnter:Connect(function() if not open then box.BackgroundTransparency = 0.92 end end)
	b.MouseLeave:Connect(function() if not open then box.BackgroundTransparency = 0.95 end end)
end

--──────────────────────────────────────────────────────────────────────────
-- 🧾 CONTENU
--──────────────────────────────────────────────────────────────────────────
local current, isOpen, buyAction = nil, false, nil
local function gold(s) return '<font color="#FFD23C">' .. s .. "</font>" end
local function rbx(n) return ROBUX .. tostring(n) end

local function render(mult)
	for _, c in ipairs(list:GetChildren()) do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
	end
	local st = state(mult)
	local x = "x" .. mult
	head.Text = "SUBSCRIBE TO " .. gold(x .. " POINTS") .. " MONTHLY?"
	subHead.Text = "Monthly subscription  •  1 month = " .. st.days .. " days  •  never renews by itself"

	local o = 0
	local function n() o += 1 return o end
	if st.perm then
		infoRow("✅", "You already own " .. gold(x .. " forever") .. "!", "No need to subscribe: your permanent pass never ends.", n(), GOLD)
	elseif st.active then
		infoRow("⏳", "Your monthly " .. x .. " is " .. gold("active"), left(st.active, st.now) .. " left. Buy again to add 1 more month (" .. st.days .. " days).", n())
	end

	sectionTitle("WHAT IT DOES", n())
	infoRow("⚡", gold(x .. " points") .. " for 1 month (" .. st.days .. " days)", "The same boost as the permanent " .. x .. " pass, starting right away.", n())
	infoRow("💤", "Works while you're AFK", "Every second you stay in the game earns boosted points.", n())
	infoRow("🎁", "Get your " .. gold("free UGC") .. " way faster", "Reach the points you need for UGC items in a fraction of the time.", n())
	infoRow("➕", "Stacks with your other boosts", "It adds on top of the boosts you already have.", n())

	sectionTitle("WHY SUBSCRIBE?", n())
	local save1 = st.permPrice - st.subPrice
	if save1 > 0 then
		local why = "Only playing for a month or two? Pay just for the time you play: 1 month costs "
			.. rbx(st.subPrice) .. " instead of " .. rbx(st.permPrice) .. " for the permanent pass, so you keep "
			.. gold(rbx(save1)) .. "."
		local save2 = st.permPrice - 2 * st.subPrice
		if save2 > 0 then
			why ..= " Even with 2 months (" .. rbx(2 * st.subPrice) .. ") you still save " .. rbx(save2) .. "."
		end
		infoRow("💰", "Save up to " .. gold(rbx(save1) .. " Robux"), why, n())
	else
		infoRow("💸", "Pay month by month", rbx(st.subPrice) .. " per month instead of " .. rbx(st.permPrice) .. " for the permanent pass.", n())
	end
	infoRow("🔒", "No surprise payments", "It never renews by itself. Each month, you decide if you want to renew.", n())

	sectionTitle("FREQUENTLY ASKED QUESTIONS", n())
	faq("Is it a monthly subscription?",
		"Yes: one purchase = " .. gold("1 month") .. " (" .. st.days .. " days) of " .. x .. " points. To keep it the next month, just buy it again.", n())
	faq("Will I be charged every month?",
		"No. You pay " .. rbx(st.subPrice) .. " once for 1 month. Nothing is ever charged automatically. When the month ends, you can renew it if you want.", n())
	faq("When does it start and end?",
		"It starts as soon as you buy it and lasts " .. st.days .. " real days (" .. (st.days * 24) .. " hours), even when you're offline.", n())
	faq("What happens when it ends?",
		"The " .. x .. " boost stops. " .. gold("All the points you earned stay yours forever.") , n())
	faq("Can I buy it again before it ends?",
		"Yes! Each purchase adds 1 more month (" .. st.days .. " days) on top of the time you have left. You never lose days.", n())
	faq("Subscription or permanent pass?",
		"The permanent pass (" .. rbx(st.permPrice) .. ") never ends. If you plan to play for " .. gold("3 months or more") .. ", the permanent pass is the better deal. To try the boost first, take the subscription.", n())
	faq("Can I have x5 and x10 at the same time?",
		"Yes. Boosts add up, like the permanent passes.", n())
	faq("I already own the permanent " .. x .. " pass.",
		"Then you can't subscribe to it: your " .. x .. " boost is already active forever (bought or gifted).", n())

	-- bouton d'achat
	buyAction = nil
	if not st.known then
		buyColor(COL.grey) ; buyLbl.Text = "CHECKING YOUR PASSES…"
		note.Text = "One moment…"
		task.delay(2, function()
			if isOpen and current == mult then getInfo(true) ; render(mult) end
		end)
	elseif st.perm then
		buyColor(COL.grey) ; buyLbl.Text = "✅ YOU OWN " .. x .. " FOREVER"
		note.Text = "You already have this boost forever (bought or gifted)."
	elseif not st.prod then
		buyColor(COL.grey) ; buyLbl.Text = "COMING SOON"
		note.Text = "This subscription is not available yet."
	else
		buyColor(COL.green)
		buyLbl.Text = (st.active and "+1 MONTH   " or "SUBSCRIBE   ") .. rbx(st.subPrice) .. " / month"
		note.Text = "Monthly  •  1 payment = 1 month (" .. st.days .. " days)  •  never renews by itself"
		local id = st.prod.id
		buyAction = function()
			pcall(function() Prompt:PromptProductPurchase(player, id) end)
		end
	end
end

local function close()
	if not isOpen then return end
	isOpen = false
	tween(root, 0.22, { Position = openPos(false) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(dim, 0.2, { BackgroundTransparency = 1 })
	task.delay(0.22, function() if not isOpen then gui.Enabled = false end end)
end
local function open(mult)
	current = mult
	getInfo(true)
	render(mult)
	list.CanvasPosition = Vector2.zero
	if isOpen then return end
	isOpen = true
	gui.Enabled = true
	fit()
	root.Position = openPos(false)
	tween(root, 0.3, { Position = openPos(true) }, Enum.EasingStyle.Back)
	dim.BackgroundTransparency = 1
	tween(dim, 0.2, { BackgroundTransparency = 0.5 })
end
closeBtn.Activated:Connect(close)
dim.Activated:Connect(close)
buyBtn.Activated:Connect(function() if buyAction then buyAction() end end)
UserInputService.InputBegan:Connect(function(input)
	if isOpen and (input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Escape) then close() end
end)

-- achat fini → la fenêtre se met à jour (le serveur pose TimedPassX5 / TimedPassX10)
for _, m in ipairs({ 5, 10 }) do
	player:GetAttributeChangedSignal("TimedPassX" .. m):Connect(function()
		if isOpen and current == m then getInfo(true) ; render(m) end
	end)
end
MPS.PromptProductPurchaseFinished:Connect(function(uid, _, purchased)
	if uid == player.UserId and purchased and isOpen then
		buyLbl.Text = "✅ THANK YOU! ACTIVATING…"
		task.delay(2.5, function() if isOpen and current then getInfo(true) ; render(current) end end)
	end
end)

--──────────────────────────────────────────────────────────────────────────
-- 🔘 BRANCHEMENT SUR TES BOUTONS « Subsciption » (sans les modifier)
--──────────────────────────────────────────────────────────────────────────
local NAMES = { subsciption = true, subscription = true, subscribtion = true, subcription = true, subsription = true }
local hooked = setmetatable({}, { __mode = "k" })
local function bySubtree(btn)
	-- le plus proche cadre qui contient UN SEUL des deux boutons d'achat
	local f = btn.Parent
	for _ = 1, 4 do
		if not f or f:IsA("ScreenGui") then break end
		local has10 = f:FindFirstChild("x10button", true) ~= nil
		local has5 = f:FindFirstChild("x5button", true) ~= nil
		if has10 and has5 then break end
		if has10 then return 10 end
		if has5 then return 5 end
		f = f.Parent
	end
	return nil
end
local function inside(g, pt)
	local p, s = g.AbsolutePosition, g.AbsoluteSize
	return s.X > 1 and s.Y > 1 and pt.X >= p.X and pt.X <= p.X + s.X and pt.Y >= p.Y and pt.Y <= p.Y + s.Y
end
local buyButtons = setmetatable({}, { __mode = "k" })
local function byScreen(btn)
	-- le cadre du shop dans lequel le bouton est réellement affiché
	local sg = btn:FindFirstAncestorWhichIsA("ScreenGui")
	if not sg or btn.AbsoluteSize.X < 1 then return nil end
	local c = btn.AbsolutePosition + btn.AbsoluteSize / 2
	local list = buyButtons[sg]
	if not list or (list[1] and not list[1].Parent) then
		list = {}
		for _, d in ipairs(sg:GetDescendants()) do
			if (d.Name == "x5button" or d.Name == "x10button") and d:IsA("GuiObject") then table.insert(list, d) end
		end
		buyButtons[sg] = list
	end
	local hits = {}
	for _, d in ipairs(list) do
		if d.Parent and d.Parent:IsA("GuiObject") and inside(d.Parent, c) then
			table.insert(hits, { m = (d.Name == "x10button") and 10 or 5, area = d.Parent.AbsoluteSize.X * d.Parent.AbsoluteSize.Y })
		end
	end
	if #hits == 0 then return nil end
	table.sort(hits, function(a, b) return a.area < b.area end)
	if #hits > 1 and hits[1].m ~= hits[2].m and hits[1].area == hits[2].area then return nil end
	return hits[1].m
end
local function multOf(btn)
	local forced = tonumber(btn:GetAttribute("SubscriptionMult"))
	if forced == 5 or forced == 10 then return forced end
	return byScreen(btn) or bySubtree(btn)
end
local function priceLabel(btn)
	local best
	for _, d in ipairs(btn:GetDescendants()) do
		if d:IsA("TextLabel") then
			if d:GetAttribute("SubUI_OrigText") ~= nil or string.find(d.Text, ROBUX, 1, true) then return d end
			if not best and string.find(d.Text, "%d%d%d") then best = d end
		end
	end
	return best
end
local function setPrice(btn, mult)
	local inf = getInfo(false)
	local prod = inf and inf.products and inf.products[tostring(mult)]
	local p = prod and price(prod.id, Enum.InfoType.Product)
	local lbl = p and priceLabel(btn)
	if lbl and lbl.Text ~= rbx(p) then lbl.Text = rbx(p) end
end
local said = setmetatable({}, { __mode = "k" })
local function diag(btn, mult)
	if said[btn] == mult then return end
	said[btn] = mult
	local inf = getInfo(false)
	local prod = inf and inf.products and inf.products[tostring(mult)]
	local forced = btn:GetAttribute("SubscriptionMult")
	print(string.format("⏳ [SubPopup] %s → x%s (%s) · produit %s · prix %s", btn:GetFullName(), tostring(mult),
		forced and "attribut SubscriptionMult" or "détection auto", prod and tostring(prod.id) or "aucun",
		prod and tostring(price(prod.id, Enum.InfoType.Product)) or "?"))
end
local function hook(btn)
	if hooked[btn] or not btn:IsA("GuiButton") then return end
	if not NAMES[string.lower((string.gsub(btn.Name, "%s", "")))] then return end
	hooked[btn] = true
	btn.Activated:Connect(function()
		local mult = multOf(btn)
		if mult then open(mult) ; setPrice(btn, mult)
		else warn("⏳ [SubPopup] bouton " .. btn:GetFullName() .. " : x5 ou x10 ? Ajoute-lui l'attribut SubscriptionMult (5 ou 10).") end
	end)
end
-- prix affiché sur tes boutons = vrai prix Roblox du bon produit (2 boutons, vérifié toutes les 2 s : coût nul)
task.spawn(function()
	while true do
		task.wait(2)
		for btn in pairs(hooked) do
			if btn.Parent and btn.AbsoluteSize.X > 1 then
				local mult = multOf(btn)
				if mult then pcall(setPrice, btn, mult) ; pcall(diag, btn, mult) end
			end
		end
	end
end)
local function watchShop(shop)
	for _, d in ipairs(shop:GetDescendants()) do hook(d) end
	shop.DescendantAdded:Connect(hook)
end
for _, c in ipairs(playerGui:GetChildren()) do
	if c.Name == "PointsShop" then watchShop(c) end
end
playerGui.ChildAdded:Connect(function(c)
	if c.Name == "PointsShop" then watchShop(c) end
end)
