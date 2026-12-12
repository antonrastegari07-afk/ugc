		if far ~= rec.far then
			rec.far = far
			rec.light.Enabled = not far
			rec.stars.Enabled = not far
		end
		if far then continue end
		local t = rec.t
		-- 🦌 il regarde autour de lui (doucement), respire, et secoue la tête si refusé
		local yaw = math.sin(t * UI.SwaySpeed) * UI.SwayAngle + math.sin(t * UI.SwaySpeed * 2.3) * UI.SwayAngle * 0.25
		if rec.shakeT0 then
			local u = (now - rec.shakeT0) / 0.7
			if u >= 1 then rec.shakeT0 = nil else yaw += math.sin(u * math.pi * 6) * 0.25 * (1 - u) end
		end
		local cf = rec.base * CFrame.Angles(0, yaw, 0) * CFrame.new(0, math.abs(math.sin(t * 1.4)) * 0.04, 0)
		if rec.state == "appear" then
			local u = (now - rec.appearT) / 0.7
			if u >= 1 then rec.state = "idle" ; setAlpha(rec, 1)
			elseif u > 0 then
				setAlpha(rec, smooth(u))
				cf = cf * CFrame.new(0, (1 - smooth(u)) * -1.5, 0)
			else
				setAlpha(rec, 0)
			end
		elseif rec.state == "wait" then
			-- il relève la tête, petit sautillement sur place
			cf = cf * CFrame.new(0, math.abs(math.sin((now - rec.waitT0) * 9)) * 0.35, 0)
			if pending[i] and now - pending[i] > 5 then
				refuseDeer(i)
				task.spawn(fetch)
			end
		end
		rec.model:PivotTo(cf)
		local want = (d <= UI.OutlineDistance and not talking) and 1 or 0
		if rec.state == "wait" then want = 1 end
		rec.outline += (want - rec.outline) * math.min(1, dt * 6)
		rec.hl.OutlineTransparency = 1 - rec.outline * 0.95
		rec.hl.Enabled = rec.outline > 0.01
		rec.prompt.Enabled = rec.state == "idle" and not talking and not (rec.cool and now < rec.cool)
	end
	-- 🛷 les rennes qui s'envolent : petit saut, puis une grande courbe vers le ciel (vers Santa), et pouf d'étoiles
	for k = #flying, 1, -1 do
		local rec = flying[k]
		any = true
		if not rec.model.Parent then table.remove(flying, k) continue end
		local u = math.clamp((now - rec.flyT0) / FLY_T, 0, 1)
		local from = rec.from
		local look = CFrame.lookAt(from.Position, from.Position + rec.dir)
		local hop = math.clamp(u / 0.18, 0, 1)
		local fly = math.clamp((u - 0.15) / 0.85, 0, 1)
		local e = fly * fly
		local pos = from.Position + rec.dir * (e * 55) + Vector3.new(0, math.sin(hop * math.pi) * 2.2 * (1 - fly) + e * 38 + fly * 3, 0)
		local pitch = -math.rad(25) * math.min(1, fly * 3)
		local legs = math.sin(now * 18) * 0.06 * fly          -- il « galope » dans les airs
		rec.model:PivotTo(CFrame.new(pos) * look.Rotation * CFrame.Angles(pitch + legs, 0, 0))
		if rec.mid.Parent then rec.mid.CFrame = rec.model:GetPivot() * CFrame.new(0, rec.size.Y / 2, 0) end
		if u > 0.8 then setAlpha(rec, 1 - (u - 0.8) / 0.2) end
		if u >= 1 then
			FX.Sparkle(pos + Vector3.new(0, rec.size.Y / 2, 0), 24, seq(Color3.new(1, 1, 1), C_GOLD, C_RED), 8)
			rec.model:Destroy()
			table.remove(flying, k)
		end
	end
	return any
end