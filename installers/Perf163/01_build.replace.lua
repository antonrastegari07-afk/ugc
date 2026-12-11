local models: { [Model]: any } = {}

-- [Perf163] valeurs d'origine gardées par pièce : si une pièce sort puis revient (streaming),
--   on ne relit pas une taille / transparence déjà changée ici (pièce cachée = 1 / rétrécie).
local origT = setmetatable({}, { __mode = "k" })
local origS = setmetatable({}, { __mode = "k" })

local function addPart(state: any, d: BasePart)
	if state.has[d] then return end -- [Perf163] jamais 2 fois la même pièce
	state.has[d] = true
	if origT[d] == nil then
		origT[d] = d.Transparency
		origS[d] = d.Size
	end
	state.sum += d.Position
	state.n += 1
	state.center = state.sum / state.n
	state.parts[#state.parts + 1] = {
		part = d,
		transp = origT[d],
		size = origS[d],
		tween = nil,
	}
	if not state.visible then
		d.Transparency = 1 -- caché au départ (local)
	end
end

local function buildModel(model: Model)
	local state = { visible = false, parts = {}, center = Vector3.zero, sum = Vector3.zero, n = 0, has = {} }
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			addPart(state, d)
		end
	end
	-- [Perf163] pièces qui arrivent plus tard (streaming) : ajoutées une par une, sans relire la map
	local conns = {}
	conns[1] = model.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			addPart(state, d)
		end
	end)
	-- [Perf163] model sorti du jeu : on l'oublie (il sera repris s'il revient)
	conns[2] = model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then
			for _, c in ipairs(conns) do
				c:Disconnect()
			end
			if models[model] == state then
				models[model] = nil
			end
		end
	end)
	return state
end
