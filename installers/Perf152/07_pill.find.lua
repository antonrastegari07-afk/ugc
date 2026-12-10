		pillLabel.Text = "Next Map in : " .. fmt(remain)
		-- les 10 dernières secondes : la pastille passe au rouge
		local hot = remain <= 10
		pillFill.Color = hot and ColorSequence.new(Color3.fromRGB(255, 110, 100), Color3.fromRGB(212, 36, 44))
			or ColorSequence.new(BLUE_HI, BLUE_LO)