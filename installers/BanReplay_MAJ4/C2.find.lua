		local streamBusy, streamAt, streamPos = false, 0, nil
		local function streamAround(pos)
			if streamBusy or not pos then return end
			local now = os.clock()
			if streamPos and (pos - streamPos).Magnitude < 40 and now - streamAt < 4 then return end
			streamBusy, streamAt, streamPos = true, now, pos
			task.spawn(function()
				pcall(function() player:RequestStreamAroundAsync(pos, 5) end)
				streamBusy = false
			end)
		end
