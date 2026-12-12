		if r.RewardImage then
			local i = f:FindFirstChild(r.RewardLabel or "ImageLabel")
			if i and i:IsA("ImageLabel") then
				i.Image = img(r.RewardImage)
				i.ScaleType = Enum.ScaleType.Fit
			end
		end
