	local win = sc.AbsoluteWindowSize.Y
	if win <= 0 then return end   -- panneau pas encore affiché : on attend
	-- [Lag188] tableau rangé (sorti du streaming) ou éteint : sa mise en page n'est plus à jour,
	-- on ne construit rien de plus (avant : les 100 lignes se construisaient en rafale, ~4 500 éléments)
	local lc188 = sc:FindFirstAncestorWhichIsA("LayerCollector")
	if lc188 then
		if not lc188.Enabled then return end
		if lc188:IsA("SurfaceGui") and not lc188.Adornee then
			local p188 = lc188.Parent
			if not (p188 and p188:IsA("BasePart")) then return end
		end
	end
	-- [Lag188] la page d'avant n'a pas encore agrandi la liste : on attend le prochain scroll
	local canvas188 = sc.AbsoluteCanvasSize.Y
	if self._pageAt188 and built > self._pageAt188 and canvas188 <= (self._canvasAt188 or 0) then return end
