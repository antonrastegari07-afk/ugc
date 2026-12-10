local DS = D.Settings or {}

-- [Perf152] 🔎 PNJ REPÉRÉS PAR ÉVÉNEMENTS (plus de scan de toute la map toutes les 3 s)
--   AVANT : 2 boucles faisaient workspace:GetDescendants() toutes les 3 secondes (repérage des PNJ +
--   marqueurs « ! » du Noob) → des dizaines de milliers d'objets parcourus d'un coup, chez CHAQUE joueur :
--   un pic CPU régulier, très visible sur mobile. MAINTENANT : la map est lue UNE fois au démarrage, puis
--   chaque PNJ est noté quand il apparaît (streaming / clone) et oublié quand il disparaît.
--   Les boucles de 3 s restent, mais ne regardent plus que la petite liste des PNJ.
local NpcScan = { set = {} }
do
	local names, attrs = { NoobNPC = true }, { "NoobNPC" }
	for _, p in pairs(D.Profiles or {}) do
		local mt = p.Match or {}
		if mt.Name then names[mt.Name] = true end
		if mt.Attribute then table.insert(attrs, mt.Attribute) end
	end
	local function isNpc(m)
		if names[m.Name] then return true end
		for _, a in ipairs(attrs) do if m:GetAttribute(a) then return true end end
		return false
	end
	local function add(d)
		if d:IsA("Model") and isNpc(d) then NpcScan.set[d] = true end
	end
	for _, d in ipairs(workspace:GetDescendants()) do add(d) end   -- une seule fois
	workspace.DescendantAdded:Connect(add)
	workspace.DescendantRemoving:Connect(function(d) if NpcScan.set[d] then NpcScan.set[d] = nil end end)
	-- copie de la liste (on peut créer des objets pendant le parcours sans risque)
	function NpcScan.list()
		local out = {}
		for m in pairs(NpcScan.set) do
			if m.Parent then table.insert(out, m) else NpcScan.set[m] = nil end
		end
		return out
	end
end
