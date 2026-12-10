import json
S='/tmp/claude-0/-home-user-ugc/895c1461-12bd-5683-921a-dd049589f009/scratchpad'
I='/home/user/ugc/installers'; OUT=I+'/Fixes151'
src=open(S+'/installer_test/Fixes150__ReplicatedStorage_WeaponSystem_WeaponController.lua').read()
def W(i,f,r,s=None):
    t = src if s is None else s
    assert t.count(f)==1,(i,t.count(f))
    open(f'{OUT}/{i}.find.lua','w').write(f); open(f'{OUT}/{i}.replace.lua','w').write(r)

# ── M1 : outils « vie précédente » + boutons qui tournent la vue ─────────────
W('M1','''	Extra.holdScope = function()
''','''	-- [Fixes151] 🔁 MORT / RÉAPPARITION : l'arme de la vie précédente reste parfois en mémoire (perso mort
	--   gardé par Roblox). Avant, elle continuait d'écouter l'écran et, en se rangeant / en disparaissant,
	--   effaçait PAR LEUR NOM les boutons (visée !) et la lunette de la NOUVELLE arme → lunette morte.
	--   Maintenant : à la mort elle se DÉBRANCHE complètement, et une arme qui n'est pas en main ne touche
	--   plus jamais à ce qui appartient à l'arme tenue.
	Extra.otherActive = function()
		local a = WeaponController.ActiveTool
		if not a or a == tool or not a.Parent then return false end
		local ch = Players.LocalPlayer.Character
		if not ch or a.Parent ~= ch then return false end
		local h = ch:FindFirstChildOfClass("Humanoid")
		return h ~= nil and h.Health > 0
	end
	Extra.detach = function()
		if Extra.detached then return end
		Extra.detached = true
		if WeaponController.ActiveTool == tool then WeaponController.ActiveTool = nil end
		if FeelConnection then FeelConnection:Disconnect(); FeelConnection = nil end
		for _, c in ipairs(conns) do c:Disconnect() end; conns = {}
		if ModeChangedConnection then ModeChangedConnection:Disconnect(); ModeChangedConnection = nil end
		if DiedConnection then DiedConnection:Disconnect(); DiedConnection = nil end
		if Extra.GA then pcall(Extra.GA.unequipped) end
		Extra.aimDragInput, Extra.aimDragLast, Extra.btnLook = nil, nil, nil
		RightDragInput, RightDragLastPos = nil, nil
		if WeaponGui then pcall(function() WeaponGui:Destroy() end); WeaponGui = nil end
		if RecoilTrack then pcall(function() RecoilTrack:Stop() end); RecoilTrack = nil end
		MyCharacter, MyHumanoid, MyPlayer, MyMouse = nil, nil, nil, nil
	end
	-- rangement de NOS objets seulement (quand une autre arme est déjà en main)
	Extra.ownCleanup = function()
		pcall(CleanupAllMobileUI)
		SCOPE.hideUI(false)
		if ScopeGui then pcall(function() ScopeGui:Destroy() end); ScopeGui, ScopeCanvas, ScopeScale = nil, nil, nil end
		scopeEls, scopeKey, scopeMaskKey = nil, nil, nil
		ScopeAlpha = 0
		if Extra.stopVM then pcall(Extra.stopVM) end   -- (StopViewmodel est défini plus bas)
	end
	-- [Fixes151] 👆 doigt posé sur un BOUTON de jeu (saut, recharge, sprint, glissade, vue, visée…) :
	--   le bouton garde son action ET, si le doigt glisse, la vue tourne (comme le bouton de tir).
	--   Seulement les boutons du combat (jamais les menus, listes, champs de texte ni le joystick).
	--   Coupure : CombatSettings.MobileLookFromButtons = false
	Extra.LOOK_GUIS = { MobileReloadGui = true, MobileAimGui = true, MobileViewGui = true, MobileInspectGui = true,
		MechanicsGui = true, PvPJumpGui = true, PvPViewGui = true }
	Extra.lookButton = function(o)
		if CS.Enabled == false or CS.MobileLookFromButtons == false then return false end
		if o:FindFirstAncestorWhichIsA("ScrollingFrame") then return false end
		local sg = o:FindFirstAncestorWhichIsA("ScreenGui")
		if not sg then return false end
		if sg.Name == "TouchGui" then return o.Name == "JumpButton" end   -- saut de Roblox (pas le joystick)
		if sg.Name == "MobileAimGui" and Extra.holdScope() then return false end   -- la lunette a déjà sa glisse
		return Extra.LOOK_GUIS[sg.Name] == true
	end
	Extra.holdScope = function()
''')
# ── M2 : l'arme mise en main devient « l'arme active » ───────────────────────
W('M2','''		MyMouse     = mouse
''','''		MyMouse     = mouse
		WeaponController.ActiveTool = tool; Extra.detached = false; Extra.stopVM = StopViewmodel   -- [Fixes151]
''')
# ── M3 : à la réapparition, l'arme de la vie précédente se débranche ─────────
W('M3','''		table.insert(conns, Players.LocalPlayer.CharacterRemoving:Connect(function()
			HardResetVisualState()
			CleanupAllMobileUI()
''','''		table.insert(conns, Players.LocalPlayer.CharacterRemoving:Connect(function()
			HardResetVisualState()
			CleanupAllMobileUI()
			Extra.detach()   -- [Fixes151] plus aucune écoute ni aucun effacement venant de l'ancienne vie
''')
# ── M4 : rangement d'une arme débranchée / pendant qu'une autre est en main ──
W('M4','''	local function OnUnequipped()
''','''	local function OnUnequipped()
		-- [Fixes151] déjà débranchée à la mort → rien à faire ; une AUTRE arme est déjà en main → on ne
		--   range que NOS objets (jamais la caméra, la visée, les boutons ni le perso de l'arme tenue)
		if Extra.detached then return end
		if Extra.otherActive() then Extra.detach(); Extra.ownCleanup() return end
		if WeaponController.ActiveTool == tool then WeaponController.ActiveTool = nil end
''')
W('M5','''	tool.Destroying:Connect(function()
		HardResetVisualState()
		CleanupAllMobileUI()
''','''	tool.Destroying:Connect(function()
		-- [Fixes151] arme d'une vie précédente, ou redonnée par le serveur pendant qu'une autre est en main :
		--   on ne range que NOS objets (avant : la lunette et les boutons de l'arme tenue étaient effacés)
		if Extra.detached or Extra.otherActive() then
			Extra.detach(); Extra.ownCleanup()
			return
		end
		HardResetVisualState()
		CleanupAllMobileUI()
''')
# ── M6 : le grand ménage PAR NOM ne touche plus l'arme en main ───────────────
W('M6','''		if SavedMouseIconEnabled ~= nil then
			UserInputService.MouseIconEnabled = SavedMouseIconEnabled; SavedMouseIconEnabled = nil
		end
		-- même logique : pas de dé-lock souris en 1re personne (switch d'arme)
		if (WeaponSharedState.IsThirdPersonLock() or IsMobile)
			and not (Extra and Extra.otherOwnsCam and Extra.otherOwnsCam()) then
''','''		-- [Fixes151] une AUTRE arme est en main : on ne range que nos objets (souris, boutons des autres : intacts)
		local otherOn = Extra and Extra.otherActive and Extra.otherActive() or false
		if SavedMouseIconEnabled ~= nil then
			if not otherOn then UserInputService.MouseIconEnabled = SavedMouseIconEnabled end
			SavedMouseIconEnabled = nil
		end
		-- même logique : pas de dé-lock souris en 1re personne (switch d'arme)
		if not otherOn and (WeaponSharedState.IsThirdPersonLock() or IsMobile)
			and not (Extra and Extra.otherOwnsCam and Extra.otherOwnsCam()) then
''')
W('M7','''		if MyPlayer then
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, ch in ipairs(pg:GetChildren()) do
					if ch.Name=="MobileFireGui"''','''		if MyPlayer and not otherOn then   -- [Fixes151]
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			if pg then
				for _, ch in ipairs(pg:GetChildren()) do
					if ch.Name=="MobileFireGui"''')
W('M8','''		RightDragInput=nil; RightDragLastPos=nil
		if FireTouchInput then WeaponSharedState.ReleaseTouch(FireTouchInput) end
''','''		RightDragInput=nil; RightDragLastPos=nil
		if Extra then Extra.btnLook = nil end   -- [Fixes151]
		if FireTouchInput then WeaponSharedState.ReleaseTouch(FireTouchInput) end
''')
# ── M9 / M10 : lunette effacée de l'extérieur → recréée aussitôt ─────────────
W('M9','''				if ScopeAlpha > 0.001 and not ScopeGui then CreateScope() end
''','''				-- [Fixes151] lunette absente OU effacée par un autre script → recréée (avant : plus jamais)
				if ScopeAlpha > 0.001 and (not ScopeGui or not ScopeGui.Parent) then CreateScope() end
''')
W('M10','''			if not ScopeGui then CreateScope() end
			LayoutScope()
''','''			if not ScopeGui or not ScopeGui.Parent then CreateScope() end   -- [Fixes151]
			LayoutScope()
''')
# ── M11 : mort = tout l'état de visée / lunette remis à zéro ─────────────────
W('M11','''		if ScopeGui then ScopeGui:Destroy(); ScopeGui=nil; ScopeCanvas=nil; ScopeScale=nil end
		ScopeAlpha = 0
''','''		if ScopeGui then ScopeGui:Destroy(); ScopeGui=nil; ScopeCanvas=nil; ScopeScale=nil end
		ScopeAlpha = 0
		scopeEls, scopeKey, scopeMaskKey = nil, nil, nil                    -- [Fixes151]
		Extra.aimDragInput, Extra.aimDragLast, Extra.btnLook = nil, nil, nil
''')
# ── M12 : bouton de visée effacé par un autre script → recréé ────────────────
W('M12','''	Extra.refreshMobileAim = function()
		local b = Extra.mobileAimButton
		if not b then return end
''','''	Extra.refreshMobileAim = function()
		local b = Extra.mobileAimButton
		if not b then return end
		-- [Fixes151] bouton effacé de l'extérieur → recréé UNE fois (au calme), seulement si l'arme est en main
		if not b:IsDescendantOf(game) then
			Extra.mobileAimButton = nil
			if not Extra.aimHeal and not Extra.detached and MyCharacter and tool.Parent == MyCharacter then
				Extra.aimHeal = true
				task.defer(function()
					Extra.aimHeal = nil
					if not Extra.detached and MyCharacter and tool.Parent == MyCharacter then pcall(Extra.createMobileAim) end
				end)
			end
			return
		end
''')
# ── M13–M15 : glisser depuis un bouton tourne la vue ─────────────────────────
W('M13','''			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			if RightDragInput or FireTouchInput == input then return end
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			-- [Combat C7] tout l'écran tourne la vue (côté gauche compris), SAUF le joystick et les boutons
			local anywhere = CS.Enabled ~= false and CS.MobileLookAnywhere ~= false
			if not anywhere and pos.X < camera.ViewportSize.X * 0.5 then return end
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			if pg then for _, o in ipairs(pg:GetGuiObjectsAtPosition(pos.X, pos.Y)) do
					if o:IsA("GuiButton") or o:IsA("TextBox") then return end
					if anywhere and (o.Name:find("Thumbstick") or (o:FindFirstAncestor("TouchGui") and o.Name ~= "TouchControlFrame")) then return end
				end end
''','''			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			if FireTouchInput == input then return end
			local pos = Vector2.new(input.Position.X, input.Position.Y)
			-- [Combat C7] tout l'écran tourne la vue (côté gauche compris), SAUF le joystick et les boutons
			local anywhere = CS.Enabled ~= false and CS.MobileLookAnywhere ~= false
			local pg = MyPlayer:FindFirstChild("PlayerGui")
			local btn = nil   -- [Fixes151] bouton de jeu sous le doigt : il pourra tourner la vue en glissant
			if pg then for _, o in ipairs(pg:GetGuiObjectsAtPosition(pos.X, pos.Y)) do
					if o:IsA("TextBox") then return end
					if o:IsA("GuiButton") then
						if Extra.lookButton(o) then btn = o; break end
						return
					end
					if anywhere and (o.Name:find("Thumbstick") or (o:FindFirstAncestor("TouchGui") and o.Name ~= "TouchControlFrame")) then return end
				end end
			if btn then
				Extra.btnLook = Extra.btnLook or {}
				Extra.btnLook[input] = { start = pos, last = pos }
				return
			end
			if RightDragInput then return end
			if not anywhere and pos.X < camera.ViewportSize.X * 0.5 then return end
''')
W('M14','''				local d = np - Extra.aimDragLast; Extra.aimDragLast = np
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
			end
''','''				local d = np - Extra.aimDragLast; Extra.aimDragLast = np
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
			elseif Extra.btnLook and Extra.btnLook[input] then   -- [Fixes151] doigt parti d'un bouton de jeu
				local L = Extra.btnLook[input]
				local np = Vector2.new(input.Position.X, input.Position.Y)
				if not L.on then
					-- simple appui (petit tremblement du doigt) : la vue ne bouge pas
					if (np - L.start).Magnitude < 12 then return end
					L.on = true; L.last = np   -- la vue part d'ici : aucun saut
					return
				end
				local d = np - L.last; L.last = np
				if RightDragInput then return end   -- un autre doigt tourne déjà la vue : pas de double rotation
				CameraYaw -= d.X * FireDragSensitivity * hipMult
				CameraPitch = math.clamp(CameraPitch - d.Y * FireDragSensitivity * hipMult, PitchMin, PitchMax)
			end
''')
W('M15','''			if input == RightDragInput then RightDragInput=nil; RightDragLastPos=nil end
			if input == FireTouchInput then
''','''			if input == RightDragInput then RightDragInput=nil; RightDragLastPos=nil end
			if Extra.btnLook then Extra.btnLook[input] = nil end   -- [Fixes151]
			if input == FireTouchInput then
''')

# ── KillConfirm : ELIMINATED ne reste plus bloqué à l'écran ─────────────────
kc=open(S+'/extracted22/StarterPlayer/StarterPlayerScripts/KillConfirm.lua').read()
W('KC1','''WC.OnKill = function(isMulti)
	if isMulti then hide(0.06) return end   -- DOUBLE KILL prend la place
	if K.OnlyInArena ~= false and player:GetAttribute("InArena") ~= true then return end
	show()
end''','''-- [Fixes151] le kill est annoncé par le script de l'ARME. Avant, « show » tournait dans ce script-là : si
--   on mourait pendant que le texte était affiché, l'arme disparaissait avec son minuteur « effacer »
--   → ELIMINATED restait à l'écran pour toujours. Maintenant tout tourne ICI (événement local), et la
--   réapparition efface le texte par sécurité. 0 boucle.
local killEvent = Instance.new("BindableEvent")
killEvent.Event:Connect(function(isMulti)
	if isMulti then hide(0.06) return end   -- DOUBLE KILL prend la place
	if K.OnlyInArena ~= false and player:GetAttribute("InArena") ~= true then return end
	show()
end)
WC.OnKill = function(isMulti) killEvent:Fire(isMulti) end
player.CharacterAdded:Connect(function() hide(0.15) end)''', kc)

P=['ReplicatedStorage','WeaponSystem','WeaponController']
base=[{"path":P,"folder":f,"edits":e} for f,e in [("Fixes128",["A1"]),("Fixes129",["R1"]),("Fixes135",["Q8"]),("Fixes137",["ZC"]),("Fixes138",["V1"]),
    ("Fixes143",["S1","S2","S3","S4","S5","S6","S7","S8","S9"]),("Fixes144",["L1","L2","L3","L4","L5","L6"]),
    ("Fixes145",["P1","P2","P3","P4","P5","P6","P7","P8","P9","P10","P11","P12","P13"]),("Fixes146",["K1"]),
    ("Fixes147",["D1","D2","D3","D4","D5","D6"]),("Fixes148",["F1","F2"]),("Fixes149",["G1","G2","G3","G4","G5","G6"]),
    ("Fixes150",["H1","H2"])]]
m={"id":"Fixes151","title":"🔭 v151 (à installer APRÈS la v150) : lunette OK après la mort, ELIMINATED ne reste plus, glisser depuis un bouton tourne la vue",
"version":1,"marker":"[Fixes151]","testroot":S+"/extracted22","bundle":"v151","baseline":base,
"targets":[{"path":P,"class":"ModuleScript","edits":["M%d"%i for i in range(1,16)]},
           {"path":['StarterPlayer','StarterPlayerScripts','KillConfirm'],"class":"LocalScript","edits":["KC1"]}],"creates":[]}
json.dump(m,open(OUT+'/manifest.json','w'),ensure_ascii=False,indent=1)
print('ok')
