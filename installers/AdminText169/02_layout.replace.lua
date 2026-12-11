		-- [AdminText169] la barre garde la largeur de son texte (jamais plus de 95 % de l'écran)
		if b.w then
			b.frame.Size = UDim2.new(0, math.min(b.w, U.viewport().X * 0.95), 0, h)
		else
			b.frame.Size = UDim2.new(math.min(U.num(MC.widthScale, 0.62)
				+ (U.isSmall() and 0.18 or 0), 0.95), 0, 0, h)
		end