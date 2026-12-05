-- 🎵 SCRIPT GUI CLIENT - Musique personnelle   [SettingsPlus v1]
-- (LocalScript dans le ScreenGui « Music Player », ResetOnSpawn = false → ne s'arrête jamais à la mort)
--
-- Nouveau : piloté depuis Settings > Audio
--   • pause / reprise · musique suivante / précédente · avancer dans la musique (barre)
--   • choisir la musique dans une liste · mode aléatoire on / off
--   • STYLE (SettingMusicStyle) : dossier de musiques choisi dans SettingsConfig.MusicStyles
--     (Christmas = Music Player > Music · Chill = Workspace > « music avant »)
-- Inchangé : SettingMusicEnabled (on/off, aussi utilisé par l'Admin Abuse pour couper la
-- musique un moment) et SettingMusicVolume. Le bouton Mute / Next du petit lecteur marche toujours.
-- Optimisé : plus de boucle à chaque image (avant : Heartbeat forçait Playing + volume 60×/s).

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local gui = script.Parent
local container = gui.Frame.Container
local buttons = container.Buttons

local icons = {
	Playing = "rbxassetid://6813750387",
	Muted = "rbxassetid://6813750121",
}
local DEFAULT_VOLUME = 0.10

local STYLES
do
	local ok, C = pcall(function() return require(ReplicatedStorage:WaitForChild("SettingsConfig", 10)) end)
	STYLES = (ok and type(C) == "table" and type(C.MusicStyles) == "table" and #C.MusicStyles > 0)
		and C.MusicStyles or { { value = 0, where = "gui", folder = "Music" } }
end

-- Le son reste dans ReplicatedStorage (comme avant) : le script « Drag » du GUI met à 0 les sons du GUI
local song = ReplicatedStorage:FindFirstChild("PlayerSound_" .. player.UserId)
if not song then
	song = Instance.new("Sound")
	song.Name = "PlayerSound_" .. player.UserId
	song.Parent = ReplicatedStorage
end
song.Looped = false

local changed = Instance.new("BindableEvent")
local M = { songs = {}, index = 0, paused = false, shuffle = true, history = {}, bag = {}, style = nil, startedAt = 0 }

-- 🔊 Volume : on/off + volume des Settings (appliqué seulement quand ça change)
local function applyVolume()
	local v = player:GetAttribute("SettingMusicVolume")
	local base = (v ~= nil) and (math.clamp(tonumber(v) or 0, 0, 100) / 100) or DEFAULT_VOLUME
	local enabled = player:GetAttribute("SettingMusicEnabled")
	if enabled == nil then enabled = true end
	song.Volume = enabled and base or 0
	if buttons:FindFirstChild("Mute") then
		buttons.Mute.Icon.Image = (song.Volume == 0) and icons.Playing or icons.Muted
	end
end
applyVolume()
player:GetAttributeChangedSignal("SettingMusicEnabled"):Connect(applyVolume)
player:GetAttributeChangedSignal("SettingMusicVolume"):Connect(applyVolume)

-- 📁 Musiques d'un style
local function loadStyle(value, depth)
	local def = STYLES[1]
	for _, s in ipairs(STYLES) do
		if s.value == value then def = s break end
	end
	local folder
	if def.where == "workspace" then
		folder = workspace:FindFirstChild(def.folder) or workspace:WaitForChild(def.folder, 5)
	else
		folder = gui:FindFirstChild(def.folder)
	end
	local list = {}
	if folder then
		for _, s in ipairs(folder:GetChildren()) do
			if s:IsA("Sound") and s.SoundId ~= "" then table.insert(list, { Name = s.Name, Id = s.SoundId }) end
		end
	end
	table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
	if #list == 0 and (depth or 0) == 0 and def ~= STYLES[1] then
		return loadStyle(STYLES[1].value, 1)   -- dossier vide / introuvable → style par défaut
	end
	return list
end

-- 🔀 Aléatoire sans répétition : chaque musique passe une fois avant de revenir
local function pickRandom()
	local n = #M.songs
	if n <= 1 then return 1 end
	if #M.bag == 0 then
		for i = 1, n do if i ~= M.index then table.insert(M.bag, i) end end
	end
	return table.remove(M.bag, math.random(1, #M.bag))
end

local function play(i, fromHistory)
	local n = #M.songs
	if n == 0 then return end
	i = math.clamp(math.floor(tonumber(i) or 1), 1, n)
	if not fromHistory and M.index ~= 0 and M.index ~= i then
		table.insert(M.history, M.index)
		if #M.history > 30 then table.remove(M.history, 1) end
	end
	for k, v in ipairs(M.bag) do
		if v == i then table.remove(M.bag, k) break end
	end
	M.index = i
	local s = M.songs[i]
	song:Stop()
	song.SoundId = s.Id
	song.TimePosition = 0
	M.paused = false
	M.startedAt = os.clock()
	song:Play()
	container.SongName.Text = s.Name
	changed:Fire()
end

local function nextSong()
	local n = #M.songs
	if n == 0 then return end
	if M.shuffle then play(pickRandom()) else play(M.index % n + 1) end
end

local function prevSong()
	if song.TimePosition > 3 then   -- comme partout : 1er appui = début de la musique
		song.TimePosition = 0
		changed:Fire()
		return
	end
	local h = table.remove(M.history)
	if h and M.songs[h] then
		play(h, true)
	elseif #M.songs > 0 then
		play((M.index - 2) % #M.songs + 1, true)
	end
end

local function setStyle(value)
	value = tonumber(value) or STYLES[1].value
	if value == M.style and #M.songs > 0 then return end
	M.style = value
	M.songs = loadStyle(value)
	M.bag, M.history, M.index = {}, {}, 0
	if #M.songs > 0 then
		play(M.shuffle and pickRandom() or 1)
	else
		song:Stop()
		container.SongName.Text = "No music"
		changed:Fire()
	end
end

song.Ended:Connect(function()
	if not M.paused then nextSong() end
end)

-- Petit lecteur (Mute / Next) : comme avant
buttons.Mute.MouseButton1Click:Connect(function()
	local current = player:GetAttribute("SettingMusicEnabled")
	if current == nil then current = true end
	player:SetAttribute("SettingMusicEnabled", not current)
end)
buttons.Next.MouseButton1Click:Connect(nextSong)

-- 🎛️ API pour Settings (SettingsUI)
_G.MusicCtl = {
	Changed  = changed.Event,
	list     = function()
		local t = {}
		for i, s in ipairs(M.songs) do t[i] = s.Name end
		return t
	end,
	index    = function() return M.index end,
	name     = function() local s = M.songs[M.index] return s and s.Name or "" end,
	play     = function(i) play(i) end,
	next     = nextSong,
	prev     = prevSong,
	paused   = function() return M.paused end,
	toggle   = function()
		if M.paused then
			M.paused = false
			M.startedAt = os.clock()
			song:Resume()
		else
			M.paused = true
			song:Pause()
		end
		changed:Fire()
	end,
	seek     = function(t)
		local len = song.TimeLength
		if len > 0 then song.TimePosition = math.clamp(tonumber(t) or 0, 0, math.max(0, len - 0.5)) end
		changed:Fire()
	end,
	position = function() return song.TimePosition end,
	length   = function() return song.TimeLength end,
	shuffle  = function() return M.shuffle end,
	setShuffle = function(on)
		M.shuffle = on == true
		M.bag = {}
		changed:Fire()
	end,
}

-- ▶️ Démarrage : on attend (max 4 s) que la sauvegarde des Settings soit appliquée
local t0 = os.clock()
while player:GetAttribute("SettingsLoaded") ~= true and os.clock() - t0 < 4 do task.wait(0.25) end
setStyle(player:GetAttribute("SettingMusicStyle"))
player:GetAttributeChangedSignal("SettingMusicStyle"):Connect(function()
	setStyle(player:GetAttribute("SettingMusicStyle"))
end)

-- ⏱️ 1 fois par seconde : texte du petit lecteur + musique bloquée (asset indisponible) → suivante
while true do
	task.wait(1)
	if gui.Frame.Visible then
		local p, l = song.TimePosition, song.TimeLength
		container.Duration.Text = string.format("%i:%02i - %i:%02i", p // 60, p % 60, l // 60, l % 60)
	end
	if not M.paused and #M.songs > 0 and not song.IsPlaying and os.clock() - M.startedAt > 8 then
		nextSong()
	end
end
