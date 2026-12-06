--[[
	🛠️ _Core — moteur d'installation commun (ModuleScript, ne tourne JAMAIS en jeu)

	Utilisé par les autres modules de ce dossier, depuis la barre de commande de Studio.

	GARANTIES
	  • TOUT OU RIEN : chaque modification est d'abord préparée en mémoire. Si UN SEUL
	    repère n'est pas trouvé exactement une fois (ton script est différent de la version
	    analysée), l'installation s'arrête et AUCUN script n'est touché.
	  • SAUVEGARDE : chaque script modifié est copié dans ServerStorage ▸ BACKUP_<nom>_v<version>
	    avant d'être changé (les scripts dans ServerStorage ne s'exécutent jamais).
	  • RELANÇABLE : déjà installé → il le dit et ne fait rien.
	  • DÉSINSTALLABLE : ("uninstall") retire exactement ce qui a été ajouté, sans toucher
	    à tes autres modifications. Si c'est impossible, il te le dit (rien n'est changé).
	  • Ctrl+Z possible juste après.
--]]

local Core = {}

local RunService    = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local CHS           = game:GetService("ChangeHistoryService")
local okSES, SES    = pcall(function() return game:GetService("ScriptEditorService") end)

local function line() print(string.rep("─", 60)) end

local function resolve(path)
	local ok, cur = pcall(function() return game:GetService(path[1]) end)
	if not ok or not cur then return nil, "service introuvable : " .. tostring(path[1]) end
	for i = 2, #path do
		local hits = {}
		for _, c in ipairs(cur:GetChildren()) do
			if c.Name == path[i] then table.insert(hits, c) end
		end
		if #hits == 0 then return nil, "introuvable : " .. table.concat(path, " ▸ ", 1, i) end
		if #hits > 1 then
			return nil, string.format("%d objets portent le même nom : %s", #hits, table.concat(path, " ▸ ", 1, i))
		end
		cur = hits[1]
	end
	return cur
end

local function count(s, sub)
	local n, i = 0, 1
	while true do
		local a, b = string.find(s, sub, i, true)
		if not a then return n end
		n += 1
		i = b + 1
	end
end

local function replaceOnce(s, find, rep)
	local a, b = string.find(s, find, 1, true)
	return string.sub(s, 1, a - 1) .. rep .. string.sub(s, b + 1)
end

local function readSource(inst)
	local src
	if okSES and SES then
		local ok, s = pcall(function() return SES:GetEditorSource(inst) end)
		if ok and type(s) == "string" then src = s end
	end
	if not src then src = inst.Source end
	return (string.gsub(src, "\r\n", "\n"))
end

local function writeSource(inst, src)
	if okSES and SES then
		pcall(function()
			SES:UpdateSourceAsync(inst, function() return src end)
		end)
		if readSource(inst) == src then return true end
	end
	pcall(function() inst.Source = src end)
	return readSource(inst) == src
end

local function pathText(path) return table.concat(path, " ▸ ") end

-- Script trouvé par son CONTENU (quand plusieurs dossiers portent le même nom) :
-- sous `root`, le script nommé `name` dont le code contient `contains`. Il en faut exactement 1.
local function search(sp)
	local root, err = resolve(sp.root)
	if not root then return nil, err end
	local hits = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d.Name == sp.name and d:IsA(sp.class or "LuaSourceContainer") then
			local ok, src = pcall(readSource, d)
			if ok and string.find(src, sp.contains, 1, true) then table.insert(hits, d) end
		end
	end
	if #hits ~= 1 then
		return nil, string.format("%d script(s) « %s » contenant « %s » sous %s (il en faut exactement 1)",
			#hits, sp.name, sp.contains, pathText(sp.root))
	end
	return hits[1]
end

-- Prépare toutes les modifications EN MÉMOIRE (rien n'est écrit ici)
local function prepare(spec, reverse)
	local plan, installed, missing = {}, 0, 0
	-- vérification préalable (ex. : une ancienne version doit d'abord être désinstallée)
	if spec.hook and spec.hook.precheck then
		local okP, e = pcall(spec.hook.precheck, reverse)
		if not okP then return nil, tostring(e) end
		if e then return nil, e end
	end
	for _, t in ipairs(spec.targets or {}) do
		local inst, err
		if t.search then inst, err = search(t.search) else inst, err = resolve(t.path) end
		if not inst then return nil, err end
		if t.class and not inst:IsA(t.class) then
			return nil, string.format("%s n'est pas un %s", pathText(t.path), t.class)
		end
		local src = readSource(inst)
		local has = string.find(src, spec.marker, 1, true) ~= nil
		if has then installed += 1 else missing += 1 end
		if has == (not reverse) then
			-- installer : déjà là → rien à faire ; désinstaller : pas là → rien à faire
			table.insert(plan, { inst = inst, t = t, skip = true })
		else
			local new = src
			local edits = t.edits
			for k = 1, #edits do
				local idx = reverse and (#edits - k + 1) or k
				local e = edits[idx]
				local from = reverse and e.replace or e.find
				local to   = reverse and e.find or e.replace
				local n = count(new, from)
				if n ~= 1 then
					return nil, string.format(
						"%s : le repère n°%d est présent %d fois (il en faut exactement 1).\n"
							.. "   → ton script n'est pas identique à la version analysée. RIEN n'a été modifié.\n"
							.. "   Début du repère : %q",
						pathText(t.path), idx, n, string.sub(from, 1, 90))
				end
				new = replaceOnce(new, from, to)
			end
			table.insert(plan, { inst = inst, t = t, old = src, new = new })
		end
	end
	for _, c in ipairs(spec.creates or {}) do
		local parent, err = resolve(c.parent)
		if not parent then return nil, err end
		local existing = parent:FindFirstChild(c.name)
		local mine = existing and existing:GetAttribute("InstalledBy") == spec.id
		if existing and not mine then
			return nil, string.format("%s ▸ %s existe déjà et n'a pas été créé par cet installeur. "
				.. "Renomme-le ou supprime-le, puis relance.", pathText(c.parent), c.name)
		end
		if mine then installed += 1 else missing += 1 end
		table.insert(plan, { create = c, parent = parent, existing = existing })
	end
	-- étape spéciale (réglages d'objets de l'interface, pas de code) : vérifiée ici, appliquée plus bas
	if spec.hook then
		local ok, st = pcall(spec.hook.prepare, reverse)
		if not ok or type(st) ~= "table" then return nil, tostring(not ok and st or "étape spéciale illisible") end
		if st.err then return nil, st.err end
		if st.installed then installed += 1 else missing += 1 end
		table.insert(plan, { hook = st })
	end
	return plan, nil, installed, missing
end

local function backupFolder(spec)
	local name = string.format("BACKUP_%s_v%s", spec.id, tostring(spec.version))
	local f = ServerStorage:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = ServerStorage
	end
	return f
end

local function beginRec(name)
	local ok, id = pcall(function() return CHS:TryBeginRecording(name) end)
	if ok and id then return id end
	pcall(function() CHS:SetWaypoint("Avant " .. name) end)
	return nil
end
local function endRec(id, name)
	if id then
		pcall(function() CHS:FinishRecording(id, Enum.FinishRecordingOperation.Commit) end)
	else
		pcall(function() CHS:SetWaypoint("Après " .. name) end)
	end
end

local function install(spec, dry)
	local plan, err, installed, missing = prepare(spec, false)
	if not plan then
		warn("⛔ " .. spec.title .. " — installation ANNULÉE :\n   " .. err)
		return false
	end
	if missing == 0 then
		print("✅ " .. spec.title .. " est déjà installé. Rien à faire.")
		return true
	end
	if installed > 0 then
		warn("⛔ " .. spec.title .. " semble installé à moitié (" .. installed .. " élément(s) déjà présent(s)).\n"
			.. "   Lance d'abord la désinstallation (\"uninstall\"), puis réinstalle. Rien n'a été modifié.")
		return false
	end
	if dry then
		print("🔎 " .. spec.title .. " — vérification OK : tous les repères ont été trouvés, l'installation peut se faire.")
		for _, p in ipairs(plan) do
			if p.create then print("   ➕ créera  " .. pathText(p.create.parent) .. " ▸ " .. p.create.name)
			elseif p.hook then for _, l in ipairs(p.hook.lines or {}) do print("   " .. l) end
			elseif not p.skip then print("   ✏️ modifiera " .. pathText(p.t.path)) end
		end
		return true
	end

	local rec = beginRec(spec.id)
	local folder = backupFolder(spec)
	local written = {}
	local ok = true
	for _, p in ipairs(plan) do
		if p.inst and not p.skip then
			local bname = table.concat(p.t.path, " _ ")
			local old = folder:FindFirstChild(bname)
			if old then old:Destroy() end
			local b = p.inst:Clone()
			pcall(function() b.Disabled = true end)
			b.Name = bname
			b:SetAttribute("BackupOf", pathText(p.t.path))
			b:SetAttribute("BackupAt", os.date("%Y-%m-%d %H:%M"))
			for _, ch in ipairs(b:GetChildren()) do ch:Destroy() end
			b.Parent = folder
			if writeSource(p.inst, p.new) then
				table.insert(written, p)
			else
				ok = false
				warn("⛔ Écriture impossible dans " .. pathText(p.t.path))
				break
			end
		end
	end
	if not ok then
		for _, p in ipairs(written) do writeSource(p.inst, p.old) end
		endRec(rec, spec.id)
		warn("⛔ " .. spec.title .. " — installation ANNULÉE, les scripts ont été remis comme avant.")
		return false
	end
	for _, p in ipairs(plan) do
		if p.create and not p.existing then
			local c = p.create
			local inst = Instance.new(c.class)
			inst.Name = c.name
			inst.Source = c.source
			inst:SetAttribute("InstalledBy", spec.id)
			inst:SetAttribute("InstalledVersion", spec.version)
			inst.Parent = p.parent
		end
	end
	local hookLines = {}
	for _, p in ipairs(plan) do
		if p.hook then
			local okH, res = pcall(spec.hook.apply)
			if okH then hookLines = res or {} else warn("⚠️ étape spéciale : " .. tostring(res)) end
		end
	end
	endRec(rec, spec.id)

	line()
	print("✅ " .. spec.title .. " — INSTALLÉ (v" .. tostring(spec.version) .. ")")
	for _, p in ipairs(plan) do
		if p.create then
			print("   ➕ créé     " .. pathText(p.create.parent) .. " ▸ " .. p.create.name)
		elseif p.hook then
			for _, l in ipairs(hookLines) do print("   " .. l) end
		elseif not p.skip then
			print("   ✏️ modifié  " .. pathText(p.t.path) .. "  (" .. #p.t.edits .. " changement(s), repère " .. spec.marker .. ")")
		end
	end
	print("   💾 copies d'origine : ServerStorage ▸ " .. folder.Name)
	print("   ↩️ pour retirer : require(<ce module>)(\"uninstall\")")
	print("   ⚠️ pense à PUBLIER le jeu pour que ça arrive sur les serveurs.")
	line()
	return true
end

local function uninstall(spec)
	local plan, err, installed = prepare(spec, true)
	if not plan then
		warn("⛔ " .. spec.title .. " — désinstallation ANNULÉE :\n   " .. err
			.. "\n   (Les copies d'origine sont toujours dans ServerStorage ▸ BACKUP_" .. spec.id .. "_v" .. tostring(spec.version) .. ")")
		return false
	end
	if installed == 0 then
		print("ℹ️ " .. spec.title .. " n'est pas installé. Rien à faire.")
		return true
	end
	local rec = beginRec(spec.id .. " uninstall")
	for _, p in ipairs(plan) do
		if p.inst and not p.skip then
			if not writeSource(p.inst, p.new) then
				warn("⛔ Écriture impossible dans " .. pathText(p.t.path))
			else
				print("   ↩️ remis comme avant : " .. pathText(p.t.path))
			end
		elseif p.create and p.existing then
			p.existing.Parent = nil
			print("   🗑️ retiré : " .. pathText(p.create.parent) .. " ▸ " .. p.create.name)
		elseif p.hook and p.hook.installed then
			local okH, res = pcall(spec.hook.revert)
			if okH then for _, l in ipairs(res or {}) do print("   " .. l) end
			else warn("⚠️ étape spéciale : " .. tostring(res)) end
		end
	end
	endRec(rec, spec.id .. " uninstall")
	print("✅ " .. spec.title .. " — DÉSINSTALLÉ")
	return true
end

function Core.run(spec, mode)
	if RunService:IsRunning() then
		warn("⛔ Arrête d'abord le test (bouton Stop), puis relance la commande.")
		return false
	end
	mode = string.lower(tostring(mode or "install"))
	if mode == "uninstall" then return uninstall(spec) end
	if mode == "check" then return install(spec, true) end
	return install(spec, false)
end

return Core
