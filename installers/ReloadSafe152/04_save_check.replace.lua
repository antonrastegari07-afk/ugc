	-- [ReloadSafe152] le joueur doit être POSÉ sur ce sol (pas en plein saut au-dessus d'un vide)
	--   et il doit y avoir la place pour le corps → sinon rien n'est gardé et il revient sur son checkpoint
	if hit.Distance > stand + 1.5 then return nil end
	local floorY = ReloadSafe.floorAt(hit.Position, params)
	if not floorY then return nil end
	local pos = Vector3.new(hit.Position.X, floorY + stand, hit.Position.Z)
	local look = hrp.CFrame.LookVector