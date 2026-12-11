local remoteView = nil   -- 🏆 fiche ouverte depuis un leaderboard (joueur absent de ce serveur)
local setTarget -- fwd

---------------------------------------------------------------------
-- [ProfileBadges168] ☑️ badge VÉRIFIÉ à GAUCHE du nom · icône Roblox Plus (Premium) à DROITE
--   (après la couronne VIP s'il en a une) + fiche « VERIFIED » : même idée que la fiche VIP,
--   mais en BLEU et BLANC (plaque bleue, contour clair, nom blanc → bleu, anneau d'avatar qui
--   tourne, reflet lent, petites étoiles, pastille « VERIFIED »).
--   Sur ce serveur : Player.HasVerifiedBadge / Player.MembershipType (donnés par Roblox).
--   Ailleurs / hors ligne : champs « verified » / « plus » de GetPublicProfile (PUBLIC PROFILE).
--   Animations par Tween, jouées SEULEMENT fiche ouverte + joueur vérifié (aucune boucle).
---------------------------------------------------------------------
local PB = {
	ver = false, plus = false, tweens = {}, stars = {},
	BLUE      = Color3.fromRGB(29, 155, 240),
	BLUE_SOFT = Color3.fromRGB(195, 230, 255),
	BLUE_DEEP = Color3.fromRGB(12, 80, 185),
	NAVY      = Color3.fromRGB(4, 28, 78),
	VER_W = 0.071, PLUS_W = 0.065, CROWN_W = 0.098, GAP = 0.012,
}
PB.badge = text(panel, utf8.char(0xE000), F.Heavy, PB.BLUE, 44, {
	Name = "VerifiedBadge", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.29, 0.095),
	Size = UDim2.fromScale(0.08, 0.065), ZIndex = 4, Visible = false,
})
new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height }, PB.badge)
PB.plusIcon = text(panel, utf8.char(0xE001), F.Heavy, C.White, 40, {
	Name = "RobloxPlusIcon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.6, 0.095),
	Size = UDim2.fromScale(0.08, 0.06), ZIndex = 4, Visible = false,
})
new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height }, PB.plusIcon)

-- plaque bleue derrière le contenu (nuit → bleu Roblox)
PB.wash = new("Frame", {
	Name = "VerifiedWash", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
	BackgroundColor3 = C.White, BackgroundTransparency = 0.3, ZIndex = 0, Visible = false,
}, panel)
corner(PB.wash, UDim.new(0, 18))
new("UIGradient", {
	Rotation = 20,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(4, 9, 22)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(8, 26, 64)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(20, 90, 185)),
	}),
}, PB.wash)
-- reflet blanc-bleu qui traverse la fiche
PB.sheen = new("Frame", {
	Name = "VerifiedSheen", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
	BackgroundColor3 = Color3.fromRGB(230, 245, 255), ZIndex = 6, Visible = false,
}, panel)
corner(PB.sheen, UDim.new(0, 18))
PB.sheenGrad = new("UIGradient", {
	Rotation = 14, Offset = Vector2.new(1, 0),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.00, 1),
		NumberSequenceKeypoint.new(0.12, 1),
		NumberSequenceKeypoint.new(0.30, 0.94),
		NumberSequenceKeypoint.new(0.50, 0.84),
		NumberSequenceKeypoint.new(0.70, 0.94),
		NumberSequenceKeypoint.new(0.88, 1),
		NumberSequenceKeypoint.new(1.00, 1),
	}),
}, PB.sheen)
-- petites étoiles blanches (losanges) qui scintillent autour de l'en-tête
for i, xy in ipairs({ { 0.255, 0.05 }, { 0.6, 0.035 }, { 0.72, 0.215 }, { 0.21, 0.245 }, { 0.47, 0.25 } }) do
	local s = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(xy[1], xy[2]),
		Size = UDim2.fromOffset(2, 2), Rotation = 45, BorderSizePixel = 0,
		BackgroundColor3 = (i % 2 == 0) and PB.BLUE_SOFT or C.White, BackgroundTransparency = 1,
		ZIndex = 5, Visible = false,
	}, panel)
	PB.stars[i] = s
end
-- pastille « VERIFIED » en tête de la rangée de badges
PB.pill = makeBadge(0, "", utf8.char(0xE000) .. " VERIFIED", C.White)
PB.pill.BackgroundColor3 = C.White
PB.pill.BackgroundTransparency = 0
new("UIGradient", {
	Rotation = 45,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(90, 190, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 120, 230)),
		ColorSequenceKeypoint.new(1.0, Color3.fromRGB(120, 205, 255)),
	}),
}, PB.pill)
do
	local ps = PB.pill:FindFirstChildOfClass("UIStroke")
	if ps then ps.Color, ps.Transparency = PB.BLUE_SOFT, 0.1 end
	local img = PB.pill:FindFirstChildOfClass("ImageLabel")
	if img then img.Visible = false end
	local pad = PB.pill:FindFirstChildOfClass("UIPadding")
	if pad then pad.PaddingLeft = UDim.new(0, 9) end
end

PB.ORIG = { nameGrad = VIP.nameGrad.Color, avGrad = VIP.avGrad.Color, nameStroke = VIP.nameStroke.Color }
PB.NAME_SEQ = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(210, 236, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(110, 190, 255)),
})
PB.AV_SEQ = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, C.White),
	ColorSequenceKeypoint.new(0.5, PB.BLUE),
	ColorSequenceKeypoint.new(1.0, C.White),
})

-- place du nom, du badge vérifié (gauche), de la couronne VIP et de l'icône Roblox Plus (droite)
function PB.layout()
	local x0 = PB.ver and (0.29 + PB.VER_W + 0.006) or 0.29
	local w = (VIP.on and NAME_W_VIP or NAME_W) - (x0 - 0.29) - (PB.plus and (PB.PLUS_W + PB.GAP) or 0)
	nameLbl.Position = UDim2.fromScale(x0, nameLbl.Position.Y.Scale)
	nameLbl.Size = UDim2.fromScale(math.max(w, 0.12), nameLbl.Size.Y.Scale)
	PB.badge.Visible = PB.ver
	PB.plusIcon.Visible = PB.plus
	if VIP.on then placeCrown() end
	if PB.plus then
		local aw = nameLbl.AbsoluteSize.X
		local textW = nameLbl.Size.X.Scale
		if aw > 0 then textW = math.min(nameLbl.TextBounds.X / aw, 1) * nameLbl.Size.X.Scale end
		local x = x0 + textW + PB.GAP
		if VIP.on then x = VIP.crown.Position.X.Scale + PB.CROWN_W + PB.GAP * 0.5 end
		PB.plusIcon.Position = UDim2.fromScale(x, 0.095)
	end
end
nameLbl:GetPropertyChangedSignal("TextBounds"):Connect(function()
	if PB.plus or PB.ver then PB.layout() end
end)

-- habillage bleu / blanc (par-dessus le style VIP s'il est VIP : la couronne VIP reste)
function PB.style()
	local v = PB.ver
	PB.wash.Visible, PB.sheen.Visible, PB.pill.Visible = v, v, v
	for _, s in ipairs(PB.stars) do s.Visible = v end
	if v then
		VIP.wash.Visible, VIP.sheen.Visible = false, false
		for _, sp in VIP.sparks do sp.f.Visible = false end
		pStroke.Color, pStroke.Thickness = PB.BLUE_SOFT, 2
		if VIP.pStrokeGrad then VIP.pStrokeGrad.Transparency = NumberSequence.new(0.05, 0.5) end
		if VIP.accentGrad then VIP.accentGrad.Color = ColorSequence.new(PB.BLUE_DEEP, PB.BLUE_SOFT) end
		VIP.nameGrad.Color, VIP.nameGrad.Enabled = PB.NAME_SEQ, true
		VIP.nameStroke.Color, VIP.nameStroke.Transparency = PB.NAVY, 0.3
		VIP.avGrad.Color, VIP.avGrad.Enabled = PB.AV_SEQ, true
		avStroke.Color, avStroke.Thickness = C.White, 3
		UGC.stroke.Color, UGC.stroke.Transparency, UGC.stroke.Thickness = PB.BLUE_SOFT, 0.35, 1.5
	else
		VIP.nameGrad.Color = PB.ORIG.nameGrad
		VIP.avGrad.Color = PB.ORIG.avGrad
		VIP.nameStroke.Color = PB.ORIG.nameStroke
		VIP.avGrad.Rotation = 45
	end
end

-- animations : seulement fiche ouverte + vérifié ; tout s'arrête à la fermeture
function PB.anim()
	local want = PB.ver and panel.Visible
	if want == (#PB.tweens > 0) then return end
	for _, t in ipairs(PB.tweens) do t:Cancel() end
	table.clear(PB.tweens)
	if not want then
		VIP.avGrad.Rotation = 45
		return
	end
	PB.sheenGrad.Offset = Vector2.new(-1, 0)
	table.insert(PB.tweens, tween(PB.sheenGrad,
		TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 5.5), { Offset = Vector2.new(1, 0) }))
	VIP.avGrad.Rotation = 0
	table.insert(PB.tweens, tween(VIP.avGrad,
		TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }))
	for i, s in ipairs(PB.stars) do
		s.BackgroundTransparency, s.Size = 1, UDim2.fromOffset(2, 2)
		table.insert(PB.tweens, tween(s,
			TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0.4 + i * 0.55),
			{ BackgroundTransparency = 0.05, Size = UDim2.fromOffset(7, 7) }))
	end
end
panel:GetPropertyChangedSignal("Visible"):Connect(PB.anim)

do
	local baseApply = applyVipStyle
	applyVipStyle = function(isVip)
		baseApply(isVip)
		local ver, plus = false, false
		if remoteView and type(remoteView.info) == "table" then
			ver = tonumber(remoteView.info.verified) == 1
			plus = tonumber(remoteView.info.plus) == 1
		elseif shown and shown.Parent then
			pcall(function()
				ver = shown.HasVerifiedBadge == true
				plus = shown.MembershipType == Enum.MembershipType.Premium
			end)
		end
		PB.ver, PB.plus = ver, plus
		PB.style()
		PB.layout()
		task.defer(PB.layout)
		PB.anim()
	end
end