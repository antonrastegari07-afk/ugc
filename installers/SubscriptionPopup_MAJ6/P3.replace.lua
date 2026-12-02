local function rbx(n) return ROBUX .. tostring(n) end
--──────────────────────────────────────────────────────────────────────────
-- 🧾 [SubPopup v6] « MY SUBSCRIPTION » : clic sur la carte verte → ce que tu as payé (date + montant),
--    quand ça se termine, et bouton pour ajouter des mois. Même place que la liste ; « BACK » pour revenir.
--──────────────────────────────────────────────────────────────────────────
local det = new("ScrollingFrame", { Position = list.Position, Size = list.Size, Visible = false,
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.new(1, 1, 1),
	ScrollBarImageTransparency = 0.6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 3 }, root)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, det)
new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, det)
local detMult = nil
local function hideDetails()
	detMult = nil
	det.Visible = false
	list.Visible = true
end
local function detCard(order, accent)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = accent or Color3.new(1, 1, 1), BackgroundTransparency = accent and 0.2 or 0.94, LayoutOrder = order }, det)
	corner(f, 10)
	if accent then new("UIStroke", { Color = accent, Thickness = 2, Transparency = 0.1 }, f) end
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end
local function detLine(parent, order, s, size, color, font)
	return text(parent, { Text = s, RichText = true, FontFace = font or F.Medium, TextSize = size or 15,
		TextColor3 = color or T.White, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order })
end
local function detTitle(label, order)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = order }, det)
	text(f, { Text = label, FontFace = F.Heavy, TextSize = 12, TextColor3 = T.Sub, Size = UDim2.new(1, 0, 1, -4),
		TextYAlignment = Enum.TextYAlignment.Bottom, TextWrapped = false })
	new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.85, BorderSizePixel = 0 }, f)
end
local function fmtDate(t) return os.date("%d/%m/%Y  at  %H:%M", t) end
local function showDetails(mult)
	for _, c in ipairs(det:GetChildren()) do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
	end
	local st = state(mult)
	local x = "x" .. mult
	local inf = getInfo(false)
	local hist = inf and type(inf.hist) == "table" and inf.hist[tostring(mult)]
	hist = type(hist) == "table" and hist or {}
	local o = 0
	local function n() o += 1 return o end
	local wasHidden = not det.Visible
	detMult = mult
	list.Visible = false
	det.Visible = true
	if wasHidden then det.CanvasPosition = Vector2.zero end

	local back = button3D(det, "<  BACK", COL.grey, UDim2.fromOffset(120, 42), 18)
	back.Parent.LayoutOrder = n()
	back.Activated:Connect(hideDetails)

	-- statut
	local c = detCard(n(), st.active and Color3.fromRGB(30, 150, 70) or nil)
	detLine(c, 1, "MY " .. x .. " SUBSCRIPTION", 19, T.White, F.Heavy)
	if st.active then
		detLine(c, 2, "ACTIVE  •  " .. gold(left(st.active, st.now) .. " left"), 16, T.White, F.Bold)
	else
		detLine(c, 2, "Not active right now.", 16, T.Sub, F.Bold)
	end

	-- fin / remise à zéro
	if st.active then
		detTitle("WHEN DOES IT END?", n())
		c = detCard(n())
		detLine(c, 1, "Ends on " .. gold(fmtDate(st.active)), 17, T.White, F.Bold)
		detLine(c, 2, "In " .. left(st.active, st.now) .. ". At that moment your " .. x .. " boost stops. "
			.. "It does NOT renew by itself: nothing is ever charged automatically. All your points stay yours.", 14, T.Sub)
	end

	-- paiements
	detTitle("MY PAYMENTS", n())
	local total = 0
	for i = #hist, 1, -1 do   -- le plus récent en haut
		local e = hist[i]
		if type(e) == "table" and tonumber(e.t) then
			local r, d = tonumber(e.r) or 0, tonumber(e.d) or st.days
			total += r
			c = detCard(n())
			detLine(c, 1, fmtDate(tonumber(e.t)), 16, T.White, F.Bold)
			local what
			if e.g then
				what = "Gift from " .. gold(tostring(e.g)) .. "  •  free for you"
			elseif r > 0 then
				what = "You paid " .. gold(rbx(r))
			else
				what = "Paid in Robux"
			end
			detLine(c, 2, what .. "  •  +" .. d .. " days", 14, T.Sub)
		end
	end
	if total > 0 then
		c = detCard(n())
		detLine(c, 1, "Total paid for " .. x .. ":  " .. gold(rbx(total)), 16, T.White, F.Bold)
	end
	if #hist == 0 then
		c = detCard(n())
		detLine(c, 1, "Your purchases made before this update are not listed here.", 15, T.White, F.Bold)
		detLine(c, 2, "Your time left is correct. Every new purchase or gift will appear here with its date and price.", 14, T.Sub)
	end

	-- ajouter des mois
	detTitle("ADD MORE MONTHS", n())
	c = detCard(n())
	detLine(c, 1, "Each purchase adds " .. gold("1 month (" .. st.days .. " days)") .. " at the END of your time left. You never lose days.", 15, T.White, F.Bold)
	local base = math.max(st.now, st.active or 0)
	detLine(c, 2, "+1 month  →  ends on " .. fmtDate(base + st.days * 86400), 14, T.Sub)
	detLine(c, 3, "+2 months  →  ends on " .. fmtDate(base + 2 * st.days * 86400) .. "  (buy 2 times)", 14, T.Sub)
	if st.prod and not st.perm then
		local id = st.prod.id
		local add = button3D(det, "+1 MONTH   " .. rbx(st.subPrice), COL.green, UDim2.new(1, 0, 0, 52), 20)
		add.Parent.LayoutOrder = n()
		add.Activated:Connect(function()
			pcall(function() Prompt:PromptProductPurchase(player, id) end)
		end)
	end
end
