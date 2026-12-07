			-- [Fixes121] 🔵 la tête suit la balle JUSQU'À l'impact (avant, sur un tir proche, elle restait
			--   figée en l'air et le flash la faisait gonfler → « boule ») et elle est invisible dans les
			--   premiers studs (plus de boule collée au canon en tir rapide).
			if head.Parent and not arrived then
				head.CFrame = CFrame.new(holder.CFrame * headA.Position)
				local tr = (hf * D < (T.HeadHideNear or 2.5)) and 1 or 0
				if head.Transparency ~= tr then head.Transparency = tr end
				if hf >= 1 then arrived = true end
			end
