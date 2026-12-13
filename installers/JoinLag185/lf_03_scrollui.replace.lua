	local fc = Instance.new("UITextSizeConstraint", footer)
	fc.MaxTextSize = 22; fc.MinTextSize = 10

	-- [JoinLag185] 🖱️ SCROLL SUR TOUS LES APPAREILS
	--   barre plus épaisse (facile à attraper) + flèches ▲ ▼ (tactile, souris) dans la marge de droite.
	--   Les flèches n'apparaissent que quand on peut aller dans ce sens.
	scroll.ScrollBarThickness         = 14
	scroll.ScrollBarImageTransparency = 0.15
	pad.PaddingRight                  = UDim.new(0, 64)
	local STEP = (CFG.entryHeight + 12) * 3
	local SCROLL_INFO = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function arrow(txt, dir)
		local bt = Instance.new("TextButton")
		bt.Name                   = dir < 0 and "ScrollUp" or "ScrollDown"
		bt.AnchorPoint            = Vector2.new(1, dir < 0 and 0 or 1)
		bt.Position               = dir < 0 and UDim2.new(1, -18, 0, 14) or UDim2.new(1, -18, 1, -14)
		bt.Size                   = UDim2.fromOffset(40, 40)
		bt.BackgroundColor3       = P.cardEdge
		bt.BackgroundTransparency = 0.1
		bt.BorderSizePixel        = 0
		bt.AutoButtonColor        = true
		bt.Selectable             = false
		bt.Text                   = txt
		bt.TextColor3             = P.white
		bt.TextScaled             = true
		bt.Font                   = Enum.Font.GothamBold
		bt.ZIndex                 = 40
		bt.Visible                = false
		bt.Parent                 = content
		Instance.new("UICorner", bt).CornerRadius = UDim.new(1, 0)
		local st = Instance.new("UIStroke")
		st.Color, st.Thickness, st.Transparency = P.accent, 2, 0.3
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = bt
		local tp = Instance.new("UIPadding")
		tp.PaddingTop, tp.PaddingBottom = UDim.new(0, 9), UDim.new(0, 9)
		tp.Parent = bt
		bt.Activated:Connect(function()
			local maxY = math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)
			local y = math.clamp(scroll.CanvasPosition.Y + dir * STEP, 0, maxY)
			tween(scroll, SCROLL_INFO, { CanvasPosition = Vector2.new(0, y) })
		end)
		return bt
	end
	local up, down = arrow("▲", -1), arrow("▼", 1)
	local function refreshArrows()
		local maxY = math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)
		local y = scroll.CanvasPosition.Y
		up.Visible   = y > 2
		down.Visible = y < maxY - 2
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(refreshArrows)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(refreshArrows)
	scroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(refreshArrows)
	task.defer(refreshArrows)

	return { content = content, scroll = scroll, msg = msg, footer = footer }
