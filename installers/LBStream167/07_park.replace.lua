			if not (b.surfaceGui.Parent and b.scroll.Parent and b.part:IsDescendantOf(Workspace)) then
				table.remove(boards, i)
				-- [LBStream167] pièce sortie du streaming, copie intacte → rangée (éteinte) au lieu d'être détruite
				if b.surfaceGui.Parent and b.scroll.Parent and b.billboard.Parent then
					local key = b.part.Name
					local old = lbParked[key]
					if old and old ~= b then
						old.view:destroy(); old.surfaceGui:Destroy(); old.billboard:Destroy()
					end
					b.surfaceGui.Enabled = false; b.surfaceGui.Adornee = nil
					b.billboard.Enabled = false;  b.billboard.Adornee = nil
					b.parkedAt = os.clock()
					lbParked[key] = b
				else
					b.view:destroy()
					b.surfaceGui:Destroy()
					b.billboard:Destroy()
					if b.src and b.src.Parent then b.src.Enabled = true end
				end
			else