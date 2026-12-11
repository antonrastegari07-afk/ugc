	-- [PvPRestrict158] ⚔️ PvP RESTRICTIONS : état, palier effectif (1 palier en moins par semaine calme), historique
	do
		local pv = profile.pvpRestrict
		local hasPv = type(pv) == "table"
		local pvColor = (hasPv and (pv.ban or pv.untilT)) and C.RED
			or ((hasPv and (tonumber(pv.total) or 0) > 0) and C.ORANGE or C.GREEN)
		local _, pvRows = statCard(body, 6, "⚔️ PvP RESTRICTIONS", pvColor)
		local function dur(sec)
			sec = math.max(0, math.floor(tonumber(sec) or 0))
			if sec >= 3600 then
				local h, m = math.floor(sec / 3600), math.floor((sec % 3600) / 60)
				return m > 0 and string.format("%dh%02d", h, m) or (h .. " h")
			end
			return math.max(1, math.ceil(sec / 60)) .. " min"
		end
		if not hasPv then
			statRow(pvRows, 1, "Status", "unavailable (PvPRestrict158 not running)", C.TEXT_DIM)
		else
			local status = pv.ban and "🚫 BANNED from PvP"
				or (pv.untilT and ("⛔ restricted · " .. dur(pv.untilT - os.time()) .. " left")) or "✅ allowed"
			statRow(pvRows, 1, "Status", status, (pv.ban or pv.untilT) and C.RED or C.GREEN)
			local lvl, maxL = tonumber(pv.level) or 0, tonumber(pv.maxLevel) or 4
			statRow(pvRows, 2, "Tier (now)", pv.ban and "ban" or (lvl .. " / " .. maxL .. (lvl >= maxL and "  → next = BAN" or "")),
				pv.ban and C.RED or (lvl > 0 and C.ORANGE or C.GREEN))
			statRow(pvRows, 3, "Total restrictions", tostring(pv.total or 0), (tonumber(pv.total) or 0) > 0 and C.ORANGE or C.TEXT_WHITE)
			if pv.last then statRow(pvRows, 4, "Last restriction", fmtAgo(pv.last), C.TEXT_GREY) end
			if pv.nextDecay then
				statRow(pvRows, 5, "Next tier drop (-1)", "in " .. dur(pv.nextDecay - os.time()), C.TEXT_GREY)
			end
			if pv.ban and pv.banAt then statRow(pvRows, 6, "Banned", fmtAgo(pv.banAt), C.RED) end
			local hist = type(pv.hist) == "table" and pv.hist or {}
			if #hist > 0 then
				statRow(pvRows, 7, "── History (newest first) ──", "", C.TEXT_DIM)
				local shown = 0
				for i = #hist, 1, -1 do
					local e = hist[i]
					shown = shown + 1
					if shown > 10 then break end
					local what = (e.k == "ban" and "🚫 PvP ban")
						or (e.k == "cleared" and "🧹 cleared by admin")
						or ("⛔ restricted " .. (e.d and dur(e.d) or "?"))
					if e.n and e.k ~= "cleared" then what = what .. "  (tier " .. e.n .. ")" end
					statRow(pvRows, 10 + shown * 2, what, e.t and fmtAgo(e.t) or "?",
						e.k == "cleared" and C.GREEN or (e.k == "ban" and C.RED or C.ORANGE))
					if e.why and e.why ~= "" then
						local d = Instance.new("Frame")
						d.Size = UDim2.new(1, 0, 0, IS_MOBILE and 14 or 16)
						d.BackgroundTransparency = 1
						d.LayoutOrder = 11 + shown * 2
						d.ZIndex = 13
						d.Parent = pvRows
						label(d, { text = "   " .. e.why, size = UDim2.fromScale(1, 1), xAlign = Enum.TextXAlignment.Left, color = C.TEXT_DIM, textSize = IS_MOBILE and 9 or 11, truncate = true, zIndex = 13 })
					end
				end
			else
				statRow(pvRows, 7, "No PvP restriction", "clean ✅", C.GREEN)
			end
		end
	end

	-- 🧪 SHADOW / TEST (fly / tp / speed) — agrégats + récent (mode test)
