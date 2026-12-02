--════════════════════════════════════════════════════════════════════════════
-- ⏳ TIMED PASS — fenêtre de choix du shop (PERMANENT ou 30 JOURS)   [TimedPass v1]
--    📍 LocalScript dans StarterPlayer ▸ StarterPlayerScripts (créé par l'installeur)
--  Les boutons x5 / x10 du shop appellent _G.TimedPassChoice(gamepassId).
--  Si l'option 30 jours n'est pas active (ID de produit = 0) → renvoie false et
--  le bouton ouvre l'achat du gamepass EXACTEMENT comme avant.
--  Les prix affichés sont lus chez Roblox : impossible d'afficher un mauvais prix.
--════════════════════════════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local RS               = game:GetService("ReplicatedStorage")
local MPS              = game:GetService("MarketplaceService")
local TweenService     = game:GetService("TweenService")
local StarterGui       = game:GetService("StarterGui")

local player = Players.LocalPlayer
local infoFn = RS:WaitForChild("TimedPassInfo", 60)
if not infoFn then return end
local okFX, FX = pcall(function() return require(RS:WaitForChild("MarketplaceServiceFX", 10)) end)
local Prompt = (okFX and FX) or MPS

local PASS_TO_MULT = { [1893682680] = 5, [1891475116] = 10 }
local info, infoAt = nil, -1e9
local function getInfo(force)
	if force or not info or os.clock() - infoAt > 20 then
		local ok, r = pcall(function() return infoFn:InvokeServer() end)
		if ok and type(r) == "table" then info, infoAt = r, os.clock() end
	end
	return info
end
task.spawn(getInfo, true)

local priceCache = {}
local function price(id, infoType)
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
	return string.format("%dh %dmin", h, math.floor((s % 3600) / 60))
end

local gui
local function close() if gui then gui:Destroy() gui = nil end end

local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do i[k] = v end
	i.Parent = parent
	return i
end
local function round(i, r) make("UICorner", { CornerRadius = UDim.new(0, r or 12) }, i) end
local FONT = Enum.Font.FredokaOne

local function option(parent, order, title, priceText, lines, color, btnText, onBuy, disabled)
	local f = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(28, 30, 44), LayoutOrder = order }, parent)
	round(f, 12)
	make("UIStroke", { Color = color, Thickness = 2 }, f)
	make("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
	make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), Font = FONT, TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = color, Text = title, LayoutOrder = 1 }, f)
	for i, l in ipairs(lines) do
		make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamMedium,
			TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(215, 218, 235),
			Text = l, LayoutOrder = 1 + i }, f)
	end
	local b = make("TextButton", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = disabled and Color3.fromRGB(70, 70, 80) or color,
		Font = FONT, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = not disabled,
		Text = btnText .. (priceText and ("   " .. priceText) or ""), LayoutOrder = 20 }, f)
	round(b, 10)
	make("UITextSizeConstraint", { MaxTextSize = 24 }, b)
	if not disabled then b.Activated:Connect(onBuy) end
	return f
end

local function open(passId, mult)
	close()
	local inf = getInfo(true)
	local k = tostring(mult)
	local prod = inf and inf.products and inf.products[k]
	local active = inf and inf.active and tonumber(inf.active[k])
	local now = inf and inf.now or os.time()
	local perm = inf and inf.perm and inf.perm[k]
	gui = make("ScreenGui", { Name = "TimedPassChoice", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60 },
		player:WaitForChild("PlayerGui"))
	local dim = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false }, gui)
	dim.Activated:Connect(close)
	local card = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.9, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(16, 18, 28) }, gui)
	make("UISizeConstraint", { MaxSize = Vector2.new(460, 2000) }, card)
	round(card, 16)
	make("UIStroke", { Color = Color3.fromRGB(255, 205, 60), Thickness = 2 }, card)
	make("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, card)
	make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, card)
	make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 34), Font = FONT, TextScaled = true,
		TextColor3 = Color3.fromRGB(255, 215, 70), Text = "⚡ x" .. mult .. " POINTS — choose how", LayoutOrder = 0 }, card)
	local x = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -4), Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = Color3.fromRGB(220, 60, 70), Text = "✕", Font = FONT, TextScaled = true, TextColor3 = Color3.new(1, 1, 1) }, card)
	round(x, 8)
	x.Activated:Connect(close)

	local permPrice = price(passId, Enum.InfoType.GamePass)
	option(card, 1, "♾️ FOREVER", permPrice and ("R$ " .. permPrice) or nil,
		{ "x" .. mult .. " points forever, one payment", "💡 Best value if you play 3+ months" },
		Color3.fromRGB(60, 200, 110), perm and "✅ OWNED" or "BUY FOREVER",
		function() close() ; Prompt:PromptGamePassPurchase(player, passId) end, perm)

	if prod and not perm then
		local subPrice = price(prod.id, Enum.InfoType.Product)
		local lines = {
			"x" .. mult .. " points for " .. prod.days .. " days",
			"🔒 No auto-renew: you are NEVER charged automatically",
			"➕ Buy again anytime to add " .. prod.days .. " more days",
		}
		if active and active > now then table.insert(lines, 1, "⏳ Active — " .. left(active, now) .. " left") end
		option(card, 2, "⏳ " .. prod.days .. " DAYS", subPrice and ("R$ " .. subPrice) or nil, lines,
			Color3.fromRGB(120, 170, 255), (active and active > now) and ("EXTEND +" .. prod.days .. " DAYS") or ("BUY " .. prod.days .. " DAYS"),
			function() close() ; Prompt:PromptProductPurchase(player, prod.id) end)
	elseif perm then
		make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), Font = Enum.Font.GothamMedium,
			TextScaled = true, TextColor3 = Color3.fromRGB(170, 175, 195), LayoutOrder = 3,
			Text = "You already own x" .. mult .. " forever — no need for the " .. (prod and prod.days or 30) .. "-day pass." }, card)
	end
end

-- appelé par les boutons x5 / x10 du shop
_G.TimedPassChoice = function(passId)
	local mult = PASS_TO_MULT[tonumber(passId) or 0]
	if not mult then return false end
	local inf = getInfo(false)
	if not inf or not inf.enabled or not (inf.products and inf.products[tostring(mult)]) then return false end
	task.spawn(open, passId, mult)
	return true
end

-- 🔔 rappels : 3 jours avant la fin (1 fois par session) et à la fin
local warned, ended = {}, {}
task.spawn(function()
	while true do
		task.wait(60)
		for _, mult in ipairs({ 5, 10 }) do
			local exp = tonumber(player:GetAttribute("TimedPassX" .. mult))
			if exp then
				ended[mult] = exp
				local s = exp - os.time()
				if s > 0 and s < 3 * 86400 and not warned[mult] then
					warned[mult] = true
					pcall(function() StarterGui:SetCore("SendNotification", { Title = "⏳ x" .. mult .. " pass",
						Text = "Ends in " .. left(exp) .. ". Extend it in the shop!", Duration = 8 }) end)
				end
			elseif ended[mult] then
				ended[mult] = nil
				pcall(function() StarterGui:SetCore("SendNotification", { Title = "⏳ x" .. mult .. " pass ended",
					Text = "Renew it (or get it forever) in the shop.", Duration = 8 }) end)
			end
		end
	end
end)
