				if not (b.surfaceGui and b.surfaceGui.Parent and b.scroll and b.scroll.Parent
					and b.part and b.part:IsDescendantOf(Workspace)) then
					table.remove(ctx.boards, i)
					-- [LBStream167] la pièce est juste sortie du streaming (ou de la map) mais notre copie est intacte :
					--   on la RANGE (éteinte, sans Adornee) au lieu de la détruire. Quand la pièce revient, la même
					--   copie est rebranchée : plus des milliers d'éléments détruits puis recréés d'un coup (gros pic sur mobile).
					if INTERACTIVE and b.part and b.surfaceGui and b.surfaceGui ~= b.src and b.surfaceGui.Parent
						and b.scroll and b.scroll.Parent then
						local key = b.part.Name
						local old = ctx.parked[key]
						if old and old ~= b then
							old.view:destroy()
							if old.surfaceGui then old.surfaceGui:Destroy() end
						end
						b.surfaceGui.Enabled = false
						b.surfaceGui.Adornee = nil
						b.parkedAt = os.clock()
						ctx.parked[key] = b
					else
						b.view:destroy()
						-- la copie cliquable vit dans le PlayerGui : on la retire aussi
						if b.surfaceGui and b.surfaceGui ~= b.src then b.surfaceGui:Destroy() end
					end
				end
			end
			-- [LBStream167] tableau rangé depuis 10 min sans revenir : libéré (mémoire)
			for key, pb in pairs(ctx.parked) do
				if os.clock() - (pb.parkedAt or 0) > 600 or not (pb.surfaceGui and pb.surfaceGui.Parent) then
					ctx.parked[key] = nil
					pb.view:destroy()
					if pb.surfaceGui then pb.surfaceGui:Destroy() end
				end
			end