		animConn = RunService.Heartbeat:Connect(function()
			local t = os.clock()
			for i = #anims, 1, -1 do
				local a = anims[i]
				if not a.obj or not a.obj.Parent then
					table.remove(anims, i)
				else
					a.fn(t, a.state, a.obj)
				end
			end
		end)