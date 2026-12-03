	-- 4) [JetSafe v2] touches du jetpack restées branchées (Espace bloqué = plus de saut)
	for _, name in ipairs(JET_ACTIONS) do
		local info = ContextActionService:GetBoundActionInfo(name)
		if info and next(info) ~= nil then
			ContextActionService:UnbindAction(name)
			cleaned = true
		end
	end

	-- 5) [JetSafe v2] bouton saut mobile caché par le jetpack
	if pg then
		local tg = pg:FindFirstChild("TouchGui")
		local f = tg and tg:FindFirstChild("TouchControlFrame")
		local jb = f and f:FindFirstChild("JumpButton")
		if jb and jb:GetAttribute("JetpackHidden") then
			jb:SetAttribute("JetpackHidden", nil)
			jb.Visible = true
			cleaned = true
		end
	end

	if cleaned then
