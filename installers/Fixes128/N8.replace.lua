	dateLbl.FontFace               = WNB.FACES.bold  -- [Fixes128] Builder Sans, plus lisible
	dateLbl.Text                   = "🗓️ " .. fmtDate(post.at)
	dateLbl.TextColor3             = Color3.fromRGB(176, 190, 212)
	dateLbl.TextSize               = f(14, 15)