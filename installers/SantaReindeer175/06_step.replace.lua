		if far ~= rec.far then
			rec.far = far
			rec.light.Enabled = not far
			rec.stars.Enabled = not far
			rec.hl.Enabled = not far          -- [SantaReindeer175] contour noir coupé de loin (perf)
		end
		if far then continue end
		local t = rec.t
		-- 🦌 (renne dessiné : il regarde autour de lui et respire) ; il secoue la tête si refusé
		local yaw = math.sin(t * UI.SwaySpeed) * UI.SwayAngle + math.sin(t * UI.SwaySpeed * 2.3) * UI.SwayAngle * 0.25
		local still = UI.SwayAngle == 0 and rec.bones ~= nil
		if rec.shakeT0 then
			still = false
			local u = (now - rec.shakeT0) / 0.7
			if u >= 1 then rec.shakeT0 = nil else yaw += math.sin(u * math.pi * 6) * 0.25 * (1 - u) end
		end
		local bob = rec.bones and 0 or math.abs(math.sin(t * 1.4)) * 0.04   -- [SantaReindeer175] le vrai renne respire avec son anim
		local cf = rec.base * CFrame.Angles(0, yaw, 0) * CFrame.new(0, bob, 0)
		if rec.state == "appear" then
			still = false
			local u = (now - rec.appearT) / 0.7
			if u >= 1 then rec.state = "idle" ; setAlpha(rec, 1)
			elseif u > 0 then
				setAlpha(rec, smooth(u))
				cf = cf * CFrame.new(0, (1 - smooth(u)) * -1.5, 0)
			else
				setAlpha(rec, 0)
			end
		elseif rec.state == "wait" then
			still = false
			-- il relève la tête, petit sautillement sur place
			cf = cf * CFrame.new(0, math.abs(math.sin((now - rec.waitT0) * 9)) * 0.35, 0)
			if pending[i] and now - pending[i] > 5 then
				refuseDeer(i)
				task.spawn(fetch)
			end
		end
		-- [SantaReindeer175] on ne redéplace le modèle que s'il bouge vraiment (immobile = 0 travail)
		if not (still and rec.placed) then
			rec.model:PivotTo(cf * rec.off)
			rec.cur = cf
			rec.placed = still
		end
		-- 🎬 anim de repos (seulement si tu es assez près)
		if rec.bones and d <= UI.AnimRadius then
			rec.animT += dt * (rec.state == "wait" and 1.8 or 1)
			poseDeer(rec, rec.animT)
		end
		-- ✨ effets d'approche (comme les pages) : lueur chaude qui respire, plus d'étoiles, lumière plus forte
		local want = (d <= UI.OutlineDistance and not talking) and 1 or 0
		if rec.state == "wait" then want = 1 end
		rec.outline += (want - rec.outline) * math.min(1, dt * 6)
		local glow = rec.outline > 0.01 and rec.outline * (0.2 + 0.08 * math.sin(t * 3.2)) or 0
		rec.hl.FillTransparency = 1 - glow
		local nearOn = rec.outline > 0.5
		if nearOn ~= rec.nearOn and rec.state ~= "wait" then
			rec.nearOn = nearOn
			rec.stars.Rate = nearOn and UI.Stars * 4 or UI.Stars
			tween(rec.light, 0.4, { Brightness = UI.LightBrightness * (nearOn and 2 or 1), Range = UI.LightRange + (nearOn and 2 or 0) })
			if nearOn then FX.Sparkle(rec.mid.Position, 8, seq(Color3.new(1, 1, 1), C_GOLD), 3) end
		end
		rec.prompt.Enabled = rec.state == "idle" and not talking and not (rec.cool and now < rec.cool)
	end
	-- 🛷 [SantaReindeer175] la collecte : 2 bonds de joie (il se tourne vers Santa) → neige + grelots → il s'envole au galop
	for k = #flying, 1, -1 do
		local rec = flying[k]
		any = true
		if not rec.model.Parent then table.remove(flying, k) continue end
		local el = now - rec.flyT0
		local from = rec.from
		local look = CFrame.lookAt(from.Position, from.Position + rec.dir)
		local A
		if el < HOP_T then
			local u = el / HOP_T
			local turn = from.Rotation:Lerp(look.Rotation, smooth(u * 1.6))
			A = CFrame.new(from.Position + Vector3.new(0, math.abs(math.sin(u * math.pi * 2)) * 1.3, 0)) * turn
		else
			if not rec.tookOff then
				rec.tookOff = true
				local feet = from.Position
				FX.Burst(feet + Vector3.new(0, 0.4, 0), 0.9, { C_SNOW, Color3.fromRGB(190, 225, 255) })
				FX.Sparkle(feet + Vector3.new(0, 1, 0), 22, seq(C_SNOW, Color3.fromRGB(190, 225, 255), C_GOLD), 9)
				FX.Sound("Jingle", rec.mid, 0.7)
				if rec.trail then rec.trail.Enabled = true end
			end
			local u = math.clamp((el - HOP_T) / FLY_T, 0, 1)
			local e = u * u
			local pos = from.Position + rec.dir * (e * 55) + Vector3.new(0, e * 38 + u * 3, 0)
			local pitch = -math.rad(25) * math.min(1, u * 3)
			local legs = math.sin(now * 18) * 0.06 * u          -- il « galope » dans les airs
			A = CFrame.new(pos) * look.Rotation * CFrame.Angles(pitch + legs, 0, 0)
			if u > 0.8 then setAlpha(rec, 1 - (u - 0.8) / 0.2) end
			if u >= 1 then
				FX.Sparkle(pos + Vector3.new(0, rec.size.Y / 2, 0), 24, seq(Color3.new(1, 1, 1), C_GOLD, C_RED), 8)
				rec.model:Destroy()
				table.remove(flying, k)
				continue
			end
		end
		rec.model:PivotTo(A * (rec.off or CFrame.identity))
		if rec.mid.Parent then rec.mid.CFrame = A * CFrame.new(0, rec.size.Y / 2, 0) end
		if rec.bones then
			rec.animT += dt * (el < HOP_T and 1.6 or 2.6)
			poseDeer(rec, rec.animT)
		end
	end
	return any
end