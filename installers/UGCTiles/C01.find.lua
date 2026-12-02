	-- 🎽 UGC RÉCUPÉRÉS
	do
		local n = profile.ugcCount or 0
		local _, uRows = statCard(body, 10, "🎽 UGC REDEEMED", n > 0 and Color3.fromRGB(255, 150, 220) or C.TEXT_DIM)
		statRow(uRows, 1, "Total items", tostring(n), n > 0 and Color3.fromRGB(255, 170, 230) or C.TEXT_GREY)
		statRow(uRows, 2, "💎 Points spent", fmtNum(profile.ugcSpent or 0), Color3.fromRGB(120, 220, 255))
		statRow(uRows, 3, "🎁 Free items", tostring(profile.ugcFree or 0), (profile.ugcFree or 0) > 0 and C.GREEN or C.TEXT_GREY)
		if profile.ugcLastAt then
			statRow(uRows, 4, "Last redeem", fmtAgo(profile.ugcLastAt), C.TEXT_GREY)
		end

		local items = profile.ugcItems or {}
		if #items > 0 then
			statRow(uRows, 5, "── History (newest first) ──", "", C.TEXT_DIM)
			for i, it in ipairs(items) do
				local line = Instance.new("Frame")
				line.Size = UDim2.new(1, 0, 0, IS_MOBILE and 26 or 32)
				line.BackgroundTransparency = 1
				line.LayoutOrder = 10 + i
				line.ZIndex = 13
				line.Parent = uRows

				local s = IS_MOBILE and 22 or 28
				local im = Instance.new("ImageLabel")
				im.Size = UDim2.new(0, s, 0, s)
				im.Position = UDim2.new(0, 0, 0.5, 0)
				im.AnchorPoint = Vector2.new(0, 0.5)
				im.BackgroundColor3 = C.BG_ITEM
				im.BorderSizePixel = 0
				im.Image = (function(v) v = tostring(v); return v:find("://") and v or ("rbxassetid://" .. v) end)(it.ai or it.a)
				im.ScaleType = Enum.ScaleType.Fit
				im.ZIndex = 14
				im.Parent = line
				corner(im, 5)

				label(line, { text = tostring(it.an or "?"),
					size = UDim2.new(0.52, -(s + 6), 1, 0), position = UDim2.new(0, s + 6, 0, 0),
					xAlign = Enum.TextXAlignment.Left, color = C.TEXT_WHITE,
					textSize = IS_MOBILE and 10 or 12, truncate = true, zIndex = 14 })

				local right = (it.f and "🎁 FREE" or ("💎 " .. fmtNum(it.p or 0)))
					.. "  ·  " .. ((SRC_LABEL and SRC_LABEL[tostring(it.s)]) or tostring(it.s))
					.. "  ·  " .. fmtAgo(it.t)
				label(line, { text = right,
					size = UDim2.new(0.48, 0, 1, 0), position = UDim2.new(0.52, 0, 0, 0),
					xAlign = Enum.TextXAlignment.Right,
					color = it.f and C.GREEN or C.TEXT_GREY,
					textSize = IS_MOBILE and 9 or 11, truncate = true, zIndex = 14 })
			end
		elseif n == 0 then
			statRow(uRows, 5, "No UGC redeemed", "—", C.TEXT_DIM)
		end
	end
