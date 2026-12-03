			local src = r and r.name and playerGui:WaitForChild(r.name, 10)
			if not src or not watching then return end
			local ok, clone = pcall(function() return src:Clone() end)
			if not ok or not clone then return end
