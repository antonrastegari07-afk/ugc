Workspace.DescendantAdded:Connect(function(d)
	if isBoard(d) then
		task.wait(0.3)
		initBoard(d)
	end
end)

-- [JoinLag185] 🖱️ MOLETTE SUR LE PANNEAU
--   Si la molette n'a pas déjà été prise par une interface, et que la souris vise le panneau
--   (face affichée, à moins de 120 studs, rien devant) : la liste défile et la caméra ne zoome pas.
--   Partout ailleurs (pas sur le panneau, menu sous la souris, souris bloquée en 1re personne /
--   shift lock) : on laisse passer, rien ne change.
do
	local UIS        = game:GetService("UserInputService")
	local CAS        = game:GetService("ContextActionService")
	local GuiService = game:GetService("GuiService")
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude

	local function screenUiUnder(x, y)
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return false end
		local ok, objs = pcall(function() return pg:GetGuiObjectsAtPosition(x, y) end)
		if not ok or type(objs) ~= "table" then return false end
		for _, o in ipairs(objs) do
			if o.Visible and o:FindFirstAncestorOfClass("ScreenGui")
				and (o:IsA("ScrollingFrame") or o:IsA("GuiButton") or (o.Active and o.BackgroundTransparency < 1)) then
				return true
			end
		end
		return false
	end

	local function boardUnderMouse()
		if UIS.MouseBehavior ~= Enum.MouseBehavior.Default then return nil end
		local cam = Workspace.CurrentCamera
		if not cam or #boards == 0 then return nil end
		local m = UIS:GetMouseLocation()
		local inset = GuiService:GetGuiInset()
		if screenUiUnder(m.X - inset.X, m.Y - inset.Y) then return nil end
		local ray = cam:ViewportPointToRay(m.X, m.Y)
		local ch = LocalPlayer.Character
		rp.FilterDescendantsInstances = ch and { ch } or {}
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * 120, rp)
		if not hit then return nil end
		for _, b in ipairs(boards) do
			if b.part == hit.Instance and b.surfaceGui.Enabled and b.scroll.Parent then
				local nrm = b.part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(b.surfaceGui.Face))
				if nrm:Dot(hit.Normal) > 0.5 then return b end
			end
		end
		return nil
	end

	CAS:BindActionAtPriority("UGCLiveWheel185", function(_, state, input)
		if state ~= Enum.UserInputState.Change then return Enum.ContextActionResult.Pass end
		local ok, b = pcall(boardUnderMouse)
		if not ok or not b then return Enum.ContextActionResult.Pass end
		local sc = b.scroll
		local maxY = math.max(0, sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y)
		local step = (CFG.entryHeight + 12) * 1.5
		local y = math.clamp(sc.CanvasPosition.Y - input.Position.Z * step, 0, maxY)
		sc.CanvasPosition = Vector2.new(0, y)
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.MouseWheel)
end
