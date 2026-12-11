--[[
	MapStage164  (ModuleScript)  — [MapSwap164]
	Emplacement : ServerScriptService > MapStage164   (utilisé par « PVPMapManager »)

	🐢→🐇 Changement de map PvP SANS gros pic de lag.
	Avant : toutes les ~10 min (manche de 600 s + vote), la nouvelle map (jusqu'à 9 816 objets pour
	Nuketown) arrivait dans le Workspace EN UNE SEULE IMAGE, et l'ancienne était détruite en une image
	aussi → le serveur « gèle » un instant et TOUS les joueurs sentent le lag, même dans l'obby.

	Maintenant :
	  • la GÉOMÉTRIE pure (pièces toutes ancrées, sans script, sans lien vers l'extérieur) arrive par
	    petits paquets (~400 objets par image ≈ 0,4 s pour la plus grosse map) dans un dossier d'attente ;
	  • puis le reste de la map (scripts, jump pads, panneaux…) arrive, et chaque paquet est remis à SA
	    place exacte dans la map, dans la MÊME image → les scripts de la map démarrent avec une map
	    complète, comme avant (ce sont les MÊMES objets : aucune référence cassée) ;
	  • l'ancienne map est détruite par petits paquets aussi (après le téléport des joueurs).
	  • Tout ce qui n'est pas sûr à 100 % (script, pièce non ancrée, soudure vers l'extérieur, modèle en
	    streaming « atomique »…) reste dans le bloc posé d'un coup : rien ne peut tomber ni casser.
	Aucune boucle permanente : le travail ne tourne que pendant un changement de map.
]]
local ServerStorage = game:GetService("ServerStorage")
local Workspace     = game:GetService("Workspace")

local M = {}
M.Budget  = 400   -- objets déplacés par image (au plus, sauf un paquet unique plus gros)
M.Chunk   = 400   -- taille max d'un paquet
M.YieldEvery = 1500   -- analyse : on rend la main toutes les 1 500 pièces analysées

local function holder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

-- Le paquet peut-il arriver en avance, seul ? (géométrie pure, ancrée, sans lien vers l'extérieur)
local function safePiece(piece)
	local list = piece:GetDescendants()
	table.insert(list, piece)
	for _, d in ipairs(list) do
		if d:IsA("LuaSourceContainer") then return false end
		if d:IsA("BasePart") and not d.Anchored then return false end
		if d:IsA("JointInstance") then
			if (d.Part0 and not d.Part0:IsDescendantOf(piece)) or (d.Part1 and not d.Part1:IsDescendantOf(piece)) then return false end
		elseif d:IsA("WeldConstraint") or d:IsA("NoCollisionConstraint") then
			if (d.Part0 and not d.Part0:IsDescendantOf(piece)) or (d.Part1 and not d.Part1:IsDescendantOf(piece)) then return false end
		elseif d:IsA("Constraint") then
			if (d.Attachment0 and not d.Attachment0:IsDescendantOf(piece)) or (d.Attachment1 and not d.Attachment1:IsDescendantOf(piece)) then return false end
		elseif d:IsA("ObjectValue") then
			if d.Value and not d.Value:IsDescendantOf(piece) then return false end
		end
	end
	return true
end

-- un modèle en streaming spécial (Atomic / Persistent…) n'est jamais découpé
local function splittable(node)
	if node:IsA("Folder") then return true end
	if node:IsA("Model") and not node:IsA("Workspace") then
		local ok, mode = pcall(function() return node.ModelStreamingMode end)
		return not ok or mode == Enum.ModelStreamingMode.Default or mode == Enum.ModelStreamingMode.Nonatomic
	end
	return false
end

-- découpe en paquets : renvoie { {piece=, parent=, n=} }
local function plan(model)
	local pieces, seen = {}, 0
	-- les objets posés à la RACINE de la map (jump pads, présentoirs, DeagleShow…) ne sont jamais avancés :
	-- des scripts les surveillent. Seul l'intérieur des gros modèles de décor (« Map », « map 1»…) l'est.
	local function walk(node, depth)
		for _, c in ipairs(node:GetChildren()) do
			local n = #c:GetDescendants() + 1
			seen += n
			if n <= M.Chunk then
				if depth > 1 and n >= 8 and safePiece(c) then
					table.insert(pieces, { piece = c, parent = node, n = n })
				end
			elseif splittable(c) then
				walk(c, depth + 1)
			end
			if seen >= M.YieldEvery then seen = 0; task.wait() end
		end
	end
	walk(model, 1)
	return pieces
end

-- Pose `model` (pas encore dans le jeu) dans `parent`, la géométrie par petits paquets.
-- Rend la main pendant la pose (≈ 1 image par paquet de 400). Ne lève jamais d'erreur : en cas de
-- souci, on revient à la pose d'un coup (comportement d'avant).
function M.place(model, parent)
	local pieces = {}
	local ok = pcall(function()
		pieces = plan(model)
		if #pieces == 0 then return end
		-- 1) on sort les paquets (hors jeu : rien n'est envoyé aux joueurs)
		local park = holder(ServerStorage, "MapStage164_Park")
		for _, p in ipairs(pieces) do p.piece.Parent = park end
		-- 2) ils arrivent dans le jeu petit à petit (dossier d'attente, hors de CurrentMap)
		local stage = holder(Workspace, "MapStage164_Arriving")
		local budget = 0
		for _, p in ipairs(pieces) do
			if budget > 0 and budget + p.n > M.Budget then budget = 0; task.wait() end
			p.piece.Parent = stage
			budget += p.n
		end
		task.wait()
		-- 3) le reste de la map arrive, et chaque paquet retourne à SA place (même image)
		model.Parent = parent
		for _, p in ipairs(pieces) do
			if p.parent == model or (p.parent and p.parent:IsDescendantOf(model)) then
				p.piece.Parent = p.parent
			else
				p.piece:Destroy()
			end
		end
		if #stage:GetChildren() == 0 then stage:Destroy() end
		if #park:GetChildren() == 0 then park:Destroy() end
	end)
	if model.Parent ~= parent then model.Parent = parent end   -- filet : la map est TOUJOURS posée
	if not ok then   -- filet : chaque paquet sorti retourne à sa place (map complète quoi qu'il arrive)
		for _, p in ipairs(pieces) do
			pcall(function() if p.piece.Parent ~= p.parent then p.piece.Parent = p.parent end end)
		end
	end
	return ok
end

-- Détruit `model` par petits paquets (ne bloque pas : tourne à part). Les scripts de la map
-- s'arrêtent d'abord (le reste est détruit en premier), puis la géométrie part petit à petit.
function M.destroy(model)
	if not model then return end
	task.spawn(function()
		local ok = pcall(function()
			local pieces = plan(model)
			local stage = holder(Workspace, "MapStage164_Leaving")
			for _, p in ipairs(pieces) do p.piece.Parent = stage end
			model:Destroy()
			local budget = 0
			for _, p in ipairs(pieces) do
				if budget > 0 and budget + p.n > M.Budget then budget = 0; task.wait() end
				p.piece:Destroy()
				budget += p.n
			end
			if #stage:GetChildren() == 0 then stage:Destroy() end
		end)
		if not ok and model.Parent then model:Destroy() end
	end)
end

return M
