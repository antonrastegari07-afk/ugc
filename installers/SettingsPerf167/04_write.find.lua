					if hide then
						d.LocalTransparencyModifier = 1
						P.hid[d] = true
					elseif P.hid[d] then
						d.LocalTransparencyModifier = 0
						P.hid[d] = nil
					end