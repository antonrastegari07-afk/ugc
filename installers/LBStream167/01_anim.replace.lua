		-- [LBStream167] une animation dont l'écran (SurfaceGui / BillboardGui / ScreenGui) est éteint
		--   ne calcule rien : tableau rangé hors streaming, écran caché… (lecture de Enabled 1 fois par écran et par image)
		local lcOn = {}
		animConn = RunService.Heartbeat:Connect(function()
			local t = os.clock()
			table.clear(lcOn)
			for i = #anims, 1, -1 do
				local a = anims[i]
				if not a.obj or not a.obj.Parent then
					table.remove(anims, i)
				else
					local lc = a.lc
					if not lc or not lc.Parent then
						lc = a.obj:FindFirstAncestorWhichIsA("LayerCollector")
						a.lc = lc
					end
					local on = true
					if lc then
						on = lcOn[lc]
						if on == nil then on = lc.Enabled; lcOn[lc] = on end
					end
					if on then a.fn(t, a.state, a.obj) end
				end
			end
		end)