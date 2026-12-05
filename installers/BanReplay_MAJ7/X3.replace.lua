local rigCount = {}

--════════════════════════════════════════════════════════════
-- 🌍 [BanReplay v7] ENREGISTRER UN JOUEUR QUI EST SUR UN AUTRE SERVEUR
--   L'admin tape un pseudo ou un ID : si le joueur est ici, on l'enregistre
--   comme avant. Sinon un ordre part vers tous les serveurs (MessagingService) ;
--   seul le serveur où se trouve le joueur l'enregistre et répond.
--   « 🔴 En cours » montre aussi les enregistrements des autres serveurs, avec
--   💾 Sauver / ⏹ Stop à distance. Un enregistrement lancé à distance se
--   sauvegarde tout seul à la fin des 10 min ou si le joueur quitte (sinon la
--   preuve serait perdue, l'admin n'étant pas sur ce serveur).
--   Coût : aucun quand personne ne s'en sert (1 abonnement MessagingService).
--   Les messages viennent uniquement des serveurs du jeu (pas des joueurs).
--════════════════════════════════════════════════════════════
local MS = game:GetService("MessagingService")
local X_TOPIC = "BanReplayCmd_v1"
local JOB = (game.JobId ~= "" and game.JobId) or ("studio_" .. string.sub(HttpService:GenerateGUID(false), 1, 8))
local xWait = {}   -- [rid] = { replies = {} }

local function xPublish(msg)
	for i = 1, 2 do
		local ok = pcall(function() MS:PublishAsync(X_TOPIC, msg) end)
		if ok then return true end
		if i == 1 then task.wait(1) end
	end
	return false
end

local function xLiveList()
	local out = {}
	for uid, r in pairs(rec) do
		if #out >= 6 then break end   -- un message MessagingService fait 1 Ko max
		table.insert(out, {
			u = uid, n = r.player and string.sub(r.player.Name, 1, 20), s = math.floor(os.clock() - r.started),
			m = r.manualUntil ~= nil, c = r.camSeen and true or false, x = r.remoteBy ~= nil,
			l = r.manualUntil and math.max(0, r.manualUntil - os.time()) or nil,
		})
	end
	return out
end

local function remoteStart(target, by)
	if not start(target, "admin à distance:" .. by, true) then
		return false, "trop d'enregistrements en cours sur ce serveur"
	end
	local uid = target.UserId
	local r = rec[uid]
	if r and not r.byAnticheat then
		r.remoteBy = by
		r.onExpire = function(why)
			if rec[uid] ~= r then return end
			if r.lastSaveAt and os.time() - r.lastSaveAt < CFG.WINDOW then return end   -- déjà sauvé (ban, 💾)
			event(uid, "admin", "sauvegarde automatique : " .. tostring(why))
			save(uid, "auto (" .. tostring(why) .. ", lancé à distance par " .. by .. ")", by)
		end
	end
	event(uid, "admin", "enregistrement lancé à distance par " .. by)
	return true
end

local function xHandle(m)
	if type(m) ~= "table" or type(m.o) ~= "string" or type(m.r) ~= "string" then return end
	if m.o == "ack" then
		if m.t ~= JOB then return end
		local w = xWait[m.r]
		if w and #w.replies < 60 then table.insert(w.replies, m) end
		return
	end
	if m.f == JOB then return end                       -- notre propre message
	if m.j ~= nil and m.j ~= JOB then return end        -- destiné à un autre serveur
	local uid = tonumber(m.u)
	local by = string.sub(tostring(m.b or "?"), 1, 30)
	local reply
	if m.o == "start" then
		local target = uid and Players:GetPlayerByUserId(uid)
		if not target then return end
		local ok, msg = remoteStart(target, by)
		reply = { ok = ok, m = msg, n = target.Name }
	elseif m.o == "save" then
		if not (uid and rec[uid]) then return end
		event(uid, "admin", "sauvegardé à distance par " .. by)
		reply = { ok = save(uid, "manuel à distance (" .. by .. ")", by) }
	elseif m.o == "stop" then
		if not (uid and rec[uid]) then return end
		stop(uid)
		reply = { ok = true }
	elseif m.o == "live" then
		local l = xLiveList()
		if #l == 0 then return end
		reply = { ok = true, l = l }
	else
		return
	end
	reply.o, reply.r, reply.t, reply.j = "ack", m.r, m.f, JOB
	xPublish(reply)
end

task.spawn(function()
	for i = 1, 6 do
		local ok = pcall(function()
			MS:SubscribeAsync(X_TOPIC, function(p)
				task.spawn(function() pcall(xHandle, p and p.Data) end)
			end)
		end)
		if ok then return end
		task.wait(5 * i)
	end
	warn("⚠️ [BanReplay] MessagingService indisponible : enregistrement à distance désactivé sur ce serveur")
end)

-- envoie un ordre et attend les réponses (firstOnly : s'arrête à la 1re)
local function xAsk(msg, secs, firstOnly)
	local rid = string.sub(HttpService:GenerateGUID(false), 1, 12)
	msg.r, msg.f = rid, JOB
	local w = { replies = {} }
	xWait[rid] = w
	if not xPublish(msg) then xWait[rid] = nil return nil end
	local t0 = os.clock()
	while os.clock() - t0 < secs do
		task.wait(0.2)
		if firstOnly and #w.replies > 0 then break end
	end
	xWait[rid] = nil
	return w.replies
end

local function resolveUid(a)
	local uid = tonumber(a)
	if not uid and type(a) == "string" then
		a = string.gsub(a, "^@", "")
		if #a >= 3 and #a <= 20 and a:match("^[%w_]+$") then
			local okN, id = pcall(function() return Players:GetUserIdFromNameAsync(a) end)
			uid = okN and id or nil
		end
	end
	uid = uid and math.floor(uid) or nil
	if uid and uid > 0 then return uid end
	return nil
end

local function xTarget(a)
	if type(a) ~= "table" then return nil end
	local uid, job = tonumber(a[1]), a[2]
	if not uid or type(job) ~= "string" or #job < 4 or #job > 80 then return nil end
	return math.floor(uid), job
end

local function xAction(player, action, a)
	if action == "xstart" then
		if not rl(player.UserId, "xs", 3) then return { ok = false, msg = "trop rapide, attends 3 s" } end
		local uid = resolveUid(a)
		if not uid then return { ok = false, msg = "joueur introuvable (tape son pseudo exact ou son ID)" } end
		local here = Players:GetPlayerByUserId(uid)
		if here then   -- sur CE serveur : comme le bouton habituel
			if not start(here, "admin:" .. player.Name, true) then return { ok = false, msg = "trop d'enregistrements en cours" } end
			event(uid, "admin", "enregistrement lancé par " .. player.Name)
			return { ok = true, remote = false, n = here.Name, uid = uid }
		end
		local replies = xAsk({ o = "start", u = uid, b = player.Name }, 6, true)
		if not replies then return { ok = false, msg = "messagerie entre serveurs indisponible, réessaie dans un instant" } end
		local r = replies[1]
		if not r then
			return { ok = false, msg = "joueur pas trouvé en ligne (pas connecté, ou son serveur n'a pas répondu en 6 s)" }
		end
		if not r.ok then return { ok = false, msg = tostring(r.m or "refusé par son serveur") } end
		return { ok = true, remote = true, n = r.n, uid = uid, job = r.j }
	elseif action == "xlive" then
		if not rl(player.UserId, "xl", 3) then return { ok = false, msg = "trop rapide, attends 3 s" } end
		local replies = xAsk({ o = "live" }, 3, false)
		if not replies then return { ok = false, msg = "messagerie entre serveurs indisponible" } end
		local out = {}
		for _, r in ipairs(replies) do
			for _, e in ipairs(type(r.l) == "table" and r.l or {}) do
				if type(e) == "table" then e.job = r.j ; table.insert(out, e) end
			end
		end
		return { ok = true, list = out }
	elseif action == "xsave" or action == "xstop" then
		if not rl(player.UserId, "xa", 1) then return { ok = false, msg = "trop rapide" } end
		local uid, job = xTarget(a)
		if not uid then return { ok = false, msg = "cible invalide" } end
		local replies = xAsk({ o = action == "xsave" and "save" or "stop", u = uid, j = job, b = player.Name }, 6, true)
		local r = replies and replies[1]
		if not r then return { ok = false, msg = "pas de réponse (le joueur a peut-être quitté son serveur)" } end
		if not r.ok then return { ok = false, msg = "sauvegarde déjà en cours, réessaie dans quelques secondes" } end
		return { ok = true }
	end
	return { ok = false, msg = "action inconnue" }
end

adminFn.OnServerInvoke = function(player, action, a)
	if not player or not ADMIN[player.UserId] then return { ok = false, msg = "non admin" } end
	if action == "xstart" or action == "xlive" or action == "xsave" or action == "xstop" then
		return xAction(player, action, a)   -- [BanReplay v7]
	end
