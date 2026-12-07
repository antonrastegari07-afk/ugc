			or d:IsA("ProximityPrompt")
			-- [Fixes128] on GARDE les attaches du corps / des accessoires (avatars récents) : les enlever
			--   détachait des morceaux → perso « chargé à moitié » dans l'écran de vote
			or (d:IsA("Constraint") and not d:IsA("AnimationConstraint") and not d:IsA("RigidConstraint")) then
