			vm.root.CFrame = cam.CFrame * off
			-- [Fixes120] 🏃 mêmes mouvements que les autres armes : bras qui descendent au saut,
			--   coup à l'atterrissage, arme qui penche en strafe et en slide. En VISÉE l'effet
			--   s'efface (lissé) → le viseur reste parfaitement aligné, le tir reste précis.
			local mo = ctx.motion and ctx.motion()
			local free = 1 - self.aimAlpha * self.aimAlpha * (3 - 2 * self.aimAlpha)
			if vm.rm then applyMotion(vm.rm, CFrame.new(), motionCF(vm.root, mo, "R", free)) end
			if vm.lm then applyMotion(vm.lm, CFrame.new(), motionCF(vm.root, mo, "L", free)) end
			local lean = (mo and mo.slide or 0) * free
			if math.abs(lean) > 1e-4 and vm.handle.Parent then
				local anchor = CFrame.new(vm.handle.Position) * cam.CFrame.Rotation
				vm.root.CFrame = anchor * CFrame.Angles(0, 0, lean) * anchor:Inverse() * vm.root.CFrame
			end
