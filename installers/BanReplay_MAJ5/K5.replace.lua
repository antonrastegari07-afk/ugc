		--  [BanReplay v5] priorité « Last » : passe après toutes les caméras du jeu
		RunService:BindToRenderStep("AdminReplayView", Enum.RenderPriority.Last.Value, function(dt)
