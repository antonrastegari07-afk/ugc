	local function CreateScope()
		if not cfg.ADS.Scope or not MyPlayer then return end
		local pg = MyPlayer:FindFirstChild("PlayerGui"); if not pg then return end
		if ScopeGui then ScopeGui:Destroy() end
		local sg = Instance.new("ScreenGui"); sg.Name="ScopeGui"; sg.ResetOnSpawn=false
		sg.IgnoreGuiInset=true; sg.DisplayOrder=7; sg.Enabled=false
		sg.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		sg.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None; sg.Parent=pg
		local cg = Instance.new("CanvasGroup"); cg.Name="Canvas"; cg.Size=UDim2.new(1,0,1,0)
		cg.BackgroundTransparency=1; cg.GroupTransparency=1; cg.Parent=sg
		ScopeScale = Instance.new("UIScale"); ScopeScale.Scale = 1.12; ScopeScale.Parent = cg
		-- bandes noires (letterbox) → fenêtre carrée centrée
		local function bar(name) local f=Instance.new("Frame"); f.Name=name
			f.BackgroundColor3=cfg.ADS.ScopeTint; f.BorderSizePixel=0; f.Parent=cg; return f end
		bar("Top"); bar("Bottom"); bar("Left"); bar("Right")
		-- lentille : cercle transparent + gros contour noir (= bord de lunette,
		-- recouvre les coins de la fenêtre carrée → rendu rond propre, sans asset)
		local lens=Instance.new("Frame"); lens.Name="Lens"; lens.AnchorPoint=Vector2.new(0.5,0.5)
		lens.Position=UDim2.new(0.5,0,0.5,0); lens.BackgroundTransparency=1; lens.Parent=cg
		local lc=Instance.new("UICorner"); lc.CornerRadius=UDim.new(1,0); lc.Parent=lens
		local ring=Instance.new("UIStroke"); ring.Name="Ring"; ring.Color=cfg.ADS.ScopeTint
		ring.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; ring.Parent=lens
		local rim=Instance.new("Frame"); rim.Name="Rim"; rim.AnchorPoint=Vector2.new(0.5,0.5)
		rim.Position=UDim2.new(0.5,0,0.5,0); rim.BackgroundTransparency=1; rim.Parent=cg
		local rimc=Instance.new("UICorner"); rimc.CornerRadius=UDim.new(1,0); rimc.Parent=rim
		local rims=Instance.new("UIStroke"); rims.Color=Color3.fromRGB(15,15,15); rims.Thickness=3; rims.Parent=rim
		-- réticule
		local function xhair(name,sx,sy) local f=Instance.new("Frame"); f.Name=name
			f.AnchorPoint=Vector2.new(0.5,0.5); f.Position=UDim2.new(0.5,0,0.5,0)
			f.Size=UDim2.new(0,sx,0,sy); f.BackgroundColor3=Color3.fromRGB(10,10,10)
			f.BorderSizePixel=0; f.Parent=cg; return f end
		xhair("XV",2,4000); xhair("XH",4000,2)
		local dot=xhair("XDot",6,6); local dc=Instance.new("UICorner"); dc.CornerRadius=UDim.new(1,0); dc.Parent=dot
		ScopeGui, ScopeCanvas = sg, cg
	end
	local function LayoutScope()
		if not ScopeGui then return end
		local vp = camera.ViewportSize
		local D = math.min(vp.X, vp.Y) * 0.86
		local centre = CursorPosLocal()
		local cx, cy = centre.X, centre.Y
		local left, top = cx - D/2, cy - D/2
		local right, bottom = cx + D/2, cy + D/2
		local cg = ScopeCanvas
		local function set(n, sx, sy, px, py)
			local f=cg:FindFirstChild(n); if f then f.Size=UDim2.fromOffset(sx,sy); f.Position=UDim2.fromOffset(px,py) end
		end
		set("Top", vp.X, math.max(0, math.ceil(top)), 0, 0)
		set("Bottom", vp.X, math.max(0, math.ceil(vp.Y - bottom)), 0, math.floor(bottom))
		set("Left", math.max(0, math.ceil(left)), math.ceil(D), 0, math.floor(top))
		set("Right", math.max(0, math.ceil(vp.X - right)), math.ceil(D), math.floor(right), math.floor(top))
		for _, name in ipairs({"Lens", "Rim", "XV", "XH", "XDot"}) do
			local part = cg:FindFirstChild(name)
			if part then part.Position = UDim2.fromOffset(cx, cy) end
		end
		local lens=cg:FindFirstChild("Lens")
		if lens then lens.Size=UDim2.fromOffset(D, D)
			local ring=lens:FindFirstChild("Ring"); if ring then ring.Thickness = D * 0.25 end
		end
		local rim=cg:FindFirstChild("Rim"); if rim then rim.Size=UDim2.fromOffset(D, D) end
	end
