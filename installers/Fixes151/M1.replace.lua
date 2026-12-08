	-- [Fixes151] 🔁 MORT / RÉAPPARITION : l'arme de la vie précédente reste parfois en mémoire (perso mort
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
