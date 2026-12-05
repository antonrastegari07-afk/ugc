	local baseDimension = math.min(screenSize.X, screenSize.Y)
	return math.clamp(baseDimension / cfg.referenceSize, cfg.minScale, cfg.maxScale)
end

-- ============================================================
-- 📱 [GlowFix v1] LAG EN ENVOYANT UN MESSAGE SUR TÉLÉPHONE
--   Avant : CHAQUE changement de taille d'écran reconstruisait TOUS les glows
--   (22 glows × des centaines de Frames). Sur téléphone, ouvrir / fermer le
--   clavier du chat change la HAUTEUR de l'écran → 2 grosses reconstructions
--   d'un coup = pic de CPU + mini freeze (et le « reçu » monte juste après,
--   parce que les données réseau arrivées pendant le freeze sont traitées
--   toutes d'un coup).
--   Maintenant : sur téléphone / tablette, un changement de HAUTEUR SEULE
--   (clavier, barre du système) est ignoré ; un vrai changement (rotation,
--   fenêtre redimensionnée) reconstruit comme avant, une seule fois, 0,4 s
--   après la fin du changement. Le rendu reste identique.
-- ============================================================
local GF_UIS = game:GetService("UserInputService")
local function viewportNeedsRebuild(st)
	local cam = workspace.CurrentCamera
	if not cam then return false end
	local v = cam.ViewportSize
	local m = math.floor(math.min(v.X, v.Y))
	if st.x == nil then st.x, st.m = v.X, m return false end
	if GF_UIS.TouchEnabled and not GF_UIS.KeyboardEnabled and math.abs(v.X - st.x) < 1 then
		return false   -- hauteur seule : clavier / barre système → rien à refaire
	end
	if math.abs(m - st.m) < 6 and math.abs(v.X - st.x) < 6 then return false end   -- quasi identique
	st.x, st.m = v.X, m
	return true
end
local function watchViewport(rebuild, alive)
	local st = {}
	viewportNeedsRebuild(st)
	local gen = 0
	local camConn
	local function hook()
		if camConn then camConn:Disconnect() end
		local cam = workspace.CurrentCamera
		if not cam then return end
		camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			gen += 1
			local my = gen
			task.delay(0.4, function()
				if my ~= gen or not alive() then return end   -- encore en train de changer
				if viewportNeedsRebuild(st) then rebuild() end
			end)
		end)
	end
	hook()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hook)
end
