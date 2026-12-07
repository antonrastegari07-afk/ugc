					-- [Fixes137] pendant un slide : ce bouton = SAUT (annule le slide + saute ; maintenir =
					--   saute en continu, exactement comme le bouton saut). Pas de nouveau slide au relâché.
					if sliding and not slideJumpInput then
						slideJumpInput = input
						slideJumpUsed[input] = true
						if slideBtn then slideBtn:SetAttribute("SlideJump", true) end
						if WeaponMechanics._jumpCancelSlide then WeaponMechanics._jumpCancelSlide() end
						RunService:BindToRenderStep("WeaponMechSlideBtnJump", Enum.RenderPriority.Input.Value + 1, function()
							if humanoid and humanoid.Health > 0 then humanoid.Jump = true end
						end)
						return
					end
					slideJumpUsed[input] = nil
					okSlide[input] = true
					slideTouch = input; slideKeyHeld = true
