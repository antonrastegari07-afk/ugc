--════════════════════════════════════════════════════════════════════════════
-- 🔬 JOIN LAG PROBE   [AntiLag184]   (LocalScript, StarterPlayerScripts)
--   Sert UNIQUEMENT aux admins : pour tous les autres joueurs le script s'arrête
--   à la 1re ligne (zéro coût).
--   Mesure les 60 premières secondes après ton arrivée dans le jeu, seconde par
--   seconde, et l'écrit dans la console (F9, ou /console dans le chat sur téléphone) :
--     • la pire image (ms) = la durée du plus gros freeze de cette seconde
--     • le nombre d'objets de la map reçus (streaming)
--     • le nombre d'éléments d'interface créés
--     • le « reçu » réseau (Ko/s) et la mémoire
--   Envoie-moi le résultat : on saura QUOI fait laguer à l'arrivée (map, interface, réseau).
--   Ne modifie rien dans le jeu, ne parle pas au serveur.
--════════════════════════════════════════════════════════════════════════════
local Players = game:GetService("Players")
local ADMIN = {
	[3203521470] = true, [11017023724] = true, [8456613930] = true,
	[8142402169] = true, [10420404767] = true,
}
local me = Players.LocalPlayer
if not me or not ADMIN[me.UserId] then return end

local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local DURATION = 60
local t0 = os.clock()
local rows = {}
local cur = { worst = 0, frames = 0, ws = 0, gui = 0 }
local total = { ws = 0, gui = 0 }

local function mem()
	local ok, v = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
	return ok and v or 0
end
local function recv()
	local ok, v = pcall(function() return Stats.DataReceiveKbps end)
	return ok and v or 0
end

local conns = {}
table.insert(conns, workspace.DescendantAdded:Connect(function() cur.ws += 1 end))
local pg = me:WaitForChild("PlayerGui", 10)
if pg then table.insert(conns, pg.DescendantAdded:Connect(function() cur.gui += 1 end)) end

local lastSec = 0
table.insert(conns, RunService.Heartbeat:Connect(function(dt)
	cur.frames += 1
	if dt > cur.worst then cur.worst = dt end
	local el = os.clock() - t0
	local sec = math.floor(el)
	if sec > lastSec then
		lastSec = sec
		total.ws += cur.ws
		total.gui += cur.gui
		table.insert(rows, string.format("%3ds | pire image %5.0f ms | %4d img/s | +%5d objets map | +%4d interface | reçu %5.0f Ko/s | mémoire %5.0f Mo",
			sec, cur.worst * 1000, cur.frames, cur.ws, cur.gui, recv(), mem()))
		cur = { worst = 0, frames = 0, ws = 0, gui = 0 }
	end
	if el >= DURATION then
		for _, c in ipairs(conns) do c:Disconnect() end
		print("════════ [JoinLagProbe184] 60 premières secondes après l'arrivée ════════")
		for _, r in ipairs(rows) do print(r) end
		print(string.format("Total : %d objets de map reçus, %d éléments d'interface créés", total.ws, total.gui))
		print("═══════════════════════════════════════════════════════════════════════")
	end
end))
