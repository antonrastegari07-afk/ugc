-- [StageLag168] animation des pièges à pics (niveau 96) optimisée.
--   Avant : chaque piège faisait PivotTo de ~42 pièces à CHAQUE image, chez TOUS les joueurs,
--   même à l'autre bout de la map (et une erreur quand le piège n'était pas chargé).
--   Maintenant : une seule boucle d'image partagée, qui n'existe QUE pendant une animation,
--   déplacement groupé (workspace:BulkMoveTo), et si le piège est loin de ta caméra ou pas
--   chargé : il est posé directement à sa place finale (aucune animation, aucun calcul).
--   Même mouvement, mêmes positions finales, mêmes collisions qu'avant.
local SL = { anims = {}, conn = nil, FAR = 260 }
function SL.ease(t, dir)
	if dir == "In" then return 1 - math.cos(t * math.pi / 2) end
	return math.sin(t * math.pi / 2)
end
function SL.collect(model)
	local pivot = model:GetPivot()
	local parts, offs = {}, {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			parts[#parts + 1] = d
			offs[#offs + 1] = pivot:ToObjectSpace(d.CFrame)
		end
	end
	return pivot, parts, offs
end
function SL.moveAll(parts, offs, cf)
	local ps, cfs = {}, {}
	for i, p in ipairs(parts) do
		if p.Parent then ps[#ps + 1] = p ; cfs[#cfs + 1] = cf * offs[i] end
	end
	if #ps > 0 then workspace:BulkMoveTo(ps, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
end
function SL.step()
	local now = os.clock()
	for model, a in pairs(SL.anims) do
		local t = math.clamp((now - a.t0) / a.dur, 0, 1)
		SL.moveAll(a.parts, a.offs, a.from:Lerp(a.to, SL.ease(t, a.dir)))
		if t >= 1 then
			SL.anims[model] = nil
			if a.cb then task.spawn(a.cb) end
		end
	end
	if next(SL.anims) == nil and SL.conn then
		SL.conn:Disconnect()
		SL.conn = nil
	end
end
local function animerModel(model, cframeCible, duree, easingStyle, easingDir, callback)
	-- piège pas chargé (streaming) : rien à animer chez toi
	if typeof(model) ~= "Instance" or not model.Parent or typeof(cframeCible) ~= "CFrame" then
		if callback then task.spawn(callback) end
		return
	end
	local pivot, parts, offs = SL.collect(model)
	local cam = workspace.CurrentCamera
	local far = cam and (cam.CFrame.Position - pivot.Position).Magnitude > SL.FAR
	if far or #parts == 0 or not duree or duree <= 0 then
		SL.anims[model] = nil
		SL.moveAll(parts, offs, cframeCible)   -- trop loin pour être vu : directement à sa place
		if callback then task.spawn(callback) end
		return
	end
	SL.anims[model] = { t0 = os.clock(), dur = duree, from = pivot, to = cframeCible, dir = easingDir,
		parts = parts, offs = offs, cb = callback }
	if not SL.conn then SL.conn = RunService.RenderStepped:Connect(SL.step) end
end

-- Réception de l'animation
trapAnimate.OnClientEvent:Connect(function(piege1, piege2, pos1, pos2, cible1, cible2, vitF, vitO)
	-- Fermeture des deux pièges
	local done1, done2 = false, false

	local function checkOuverture()
		if done1 and done2 then
			task.wait(0.2)
			-- Ouverture
			animerModel(piege1, pos1, vitO, "Sine", "Out")
			animerModel(piege2, pos2, vitO, "Sine", "Out")
		end
	end

	animerModel(piege1, cible1, vitF, "Sine", "In", function()
		done1 = true
		checkOuverture()
	end)

	animerModel(piege2, cible2, vitF, "Sine", "In", function()
		done2 = true
		checkOuverture()
	end)
end)