--════════════════════════════════════════════════════════════════════════════
-- 🔬 JOIN LAG PROBE v185   [JoinLag185]   (LocalScript, StarterPlayerScripts)
--   Sert UNIQUEMENT aux admins : pour tous les autres joueurs le script s'arrête
--   à la 1re ligne (zéro coût).
--   Comme la sonde 184 (60 premières secondes, seconde par seconde, console F9),
--   mais elle dit en plus QUI crée les éléments d'interface : le nom de chaque
--   écran / panneau du PlayerGui (ex. « LB_PointsLeaderboard » = un leaderboard).
--   Les interfaces réservées aux admins sont marquées [admin] : un joueur normal
--   ne les reçoit pas, il faut les ignorer.
--   Ne modifie rien dans le jeu, ne parle pas au serveur.
--════════════════════════════════════════════════════════════════════════════
local Players = game:GetService("Players")
local ADMIN = {
	[3203521470] = true, [11017023724] = true, [8456613930] = true,
	[8142402169] = true, [10420404767] = true,
}
local me = Players.LocalPlayer
if not me or not ADMIN[me.UserId] then return end

-- la sonde 184 (si elle est encore là) s'arrête : une seule mesure à la fois
local old = script.Parent and script.Parent:FindFirstChild("JoinLagProbe184")
if old and old:IsA("LocalScript") then old.Disabled = true end

local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local DURATION = 60
local ADMIN_GUI = {
	AdminTools = true, AdminPanel = true, AC_Detail = true,
	AdminPurchaseSummary = true, AdminReplayUI = true,
}
local t0 = os.clock()
local rows = {}
local cur = { worst = 0, frames = 0, ws = 0, gui = 0, by = {} }
local total = { ws = 0, gui = 0, by = {} }

local function mem()
	local ok, v = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
	return ok and v or 0
end
local function recv()
	local ok, v = pcall(function() return Stats.DataReceiveKbps end)
	return ok and v or 0
end
local function label(name)
	if ADMIN_GUI[name] then return name .. " [admin]" end
	return name
end
local function top(by, k)
	local arr = {}
	for name, c in pairs(by) do table.insert(arr, { name, c }) end
	table.sort(arr, function(a, b) return a[2] > b[2] end)
	local out = {}
	for i = 1, math.min(k, #arr) do
		out[i] = string.format("%s %d", label(arr[i][1]), arr[i][2])
	end
	return table.concat(out, ", "), arr
end

local conns = {}
table.insert(conns, workspace.DescendantAdded:Connect(function() cur.ws += 1 end))
local pg = me:WaitForChild("PlayerGui", 10)
if pg then
	table.insert(conns, pg.DescendantAdded:Connect(function(d)
		cur.gui += 1
		-- remonte jusqu'à l'écran / panneau de 1er niveau du PlayerGui
		local p, guard = d, 0
		while p and p.Parent and p.Parent ~= pg and guard < 60 do
			p = p.Parent
			guard += 1
		end
		local name = (p and p.Parent == pg) and p.Name or "?"
		cur.by[name] = (cur.by[name] or 0) + 1
	end))
end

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
		for name, c in pairs(cur.by) do total.by[name] = (total.by[name] or 0) + c end
		local line = string.format("%3ds | pire image %5.0f ms | %4d img/s | +%5d objets map | +%5d interface | reçu %5.0f Ko/s | mémoire %5.0f Mo",
			sec, cur.worst * 1000, cur.frames, cur.ws, cur.gui, recv(), mem())
		if cur.gui >= 100 then
			line = line .. "\n      ↳ " .. (top(cur.by, 4))
		end
		table.insert(rows, line)
		cur = { worst = 0, frames = 0, ws = 0, gui = 0, by = {} }
	end
	if el >= DURATION then
		for _, c in ipairs(conns) do c:Disconnect() end
		print("════════ [JoinLagProbe185] 60 premières secondes après l'arrivée ════════")
		for _, r in ipairs(rows) do print(r) end
		print(string.format("Total : %d objets de map reçus, %d éléments d'interface créés", total.ws, total.gui))
		local _, arr = top(total.by, 0)
		local adminN = 0
		for _, e in ipairs(arr) do if ADMIN_GUI[e[1]] then adminN += e[2] end end
		print(string.format("Dont %d dans des interfaces admin (un joueur normal ne les a pas)", adminN))
		print("Plus gros créateurs d'interface :")
		for i = 1, math.min(15, #arr) do
			print(string.format("   %2d. %-34s %6d", i, label(arr[i][1]), arr[i][2]))
		end
		print("═══════════════════════════════════════════════════════════════════════")
	end
end))
