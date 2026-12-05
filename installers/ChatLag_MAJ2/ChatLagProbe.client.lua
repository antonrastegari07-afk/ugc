--════════════════════════════════════════════════════════════════════════════
-- 🔬 CHAT LAG PROBE   [ChatLagProbe v1]   (LocalScript, StarterPlayerScripts)
--   Sert UNIQUEMENT aux admins : pour tous les autres joueurs le script
--   s'arrête à la 1re ligne (zéro coût).
--   Quand un admin ouvre la barre du chat ou envoie un message, il mesure
--   pendant 4 s ce qui se passe et l'écrit dans la console (F9, ou tape
--   /console dans le chat sur téléphone) :
--     • la pire image (ms) = la durée du freeze
--     • le « reçu » réseau max (Ko/s)
--     • les changements de taille d'écran (clavier)
--     • le nombre d'éléments d'interface / d'objets créés
--     • la mémoire gagnée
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
local TextChatService = game:GetService("TextChatService")
local UIS = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local busy = false
local function probe(why)
	if busy then return end
	busy = true
	local t0 = os.clock()
	local worst, worstAt, frames = 0, 0, 0
	local recvMax, sendMax = 0, 0
	local vpChanges = {}
	local guiAdded, wsAdded = 0, 0
	local memBefore = 0
	pcall(function() memBefore = Stats:GetTotalMemoryUsageMb() end)
	local conns = {}
	local cam = workspace.CurrentCamera
	if cam then
		table.insert(conns, cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			local v = cam.ViewportSize
			table.insert(vpChanges, string.format("%dx%d à %.2fs", v.X, v.Y, os.clock() - t0))
		end))
	end
	local pg = me:FindFirstChildOfClass("PlayerGui")
	if pg then table.insert(conns, pg.DescendantAdded:Connect(function() guiAdded += 1 end)) end
	table.insert(conns, workspace.DescendantAdded:Connect(function() wsAdded += 1 end))
	table.insert(conns, RunService.Heartbeat:Connect(function(dt)
		frames += 1
		if dt > worst then worst, worstAt = dt, os.clock() - t0 end
		local okR, r = pcall(function() return Stats.DataReceiveKbps end)
		if okR and r and r > recvMax then recvMax = r end
		local okS, s = pcall(function() return Stats.DataSendKbps end)
		if okS and s and s > sendMax then sendMax = s end
	end))
	task.delay(4, function()
		for _, c in ipairs(conns) do c:Disconnect() end
		local memAfter = memBefore
		pcall(function() memAfter = Stats:GetTotalMemoryUsageMb() end)
		print(string.format(
			"🔬 [ChatLagProbe] %s → pire image %d ms (à %.2fs) · %d images en 4 s · reçu max %.0f Ko/s · envoyé max %.0f Ko/s"
				.. " · écran changé %d fois%s · interface +%d éléments · workspace +%d objets · mémoire %+.1f Mo",
			why, math.floor(worst * 1000), worstAt, frames, recvMax, sendMax, #vpChanges,
			#vpChanges > 0 and (" (" .. table.concat(vpChanges, ", ") .. ")") or "",
			guiAdded, wsAdded, memAfter - memBefore))
		busy = false
	end)
end

pcall(function()
	TextChatService.SendingMessage:Connect(function() probe("message envoyé") end)
end)
pcall(function()
	local bar = TextChatService:WaitForChild("ChatInputBarConfiguration", 10)
	if bar then
		bar:GetPropertyChangedSignal("IsFocused"):Connect(function()
			probe(bar.IsFocused and "barre du chat ouverte (clavier)" or "barre du chat fermée")
		end)
	end
end)
UIS.TextBoxFocused:Connect(function() probe("zone de texte ouverte") end)
print("🔬 [ChatLagProbe] actif (admin) : ouvre le chat / envoie un message puis regarde la console")
