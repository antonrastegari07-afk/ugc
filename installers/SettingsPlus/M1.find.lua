-- SCRIPT GUI CLIENT - Musique personnelle qui ne s'arrête pas à la mort
-- Placez ce LocalScript dans votre ScreenGui
-- MODIF : écoute les attributs SettingMusicEnabled / SettingMusicVolume
--         écrits par le panneau Settings. Le bouton Mute continue de marcher
--         exactement comme avant, mais il met aussi à jour l'attribut pour
--         rester synchronisé avec le panneau Settings.

local icons = {
	Playing = "rbxassetid://6813750387",
	Muted = "rbxassetid://6813750121",
}

-- Volume de base (si aucun setting n'est défini). Correspond à l'ancien comportement.
local DEFAULT_VOLUME = 0.10

local Player = {
	CurrentIndex = 1,
	Songs = {},
	Volume = DEFAULT_VOLUME,
	PlayNext = Instance.new("BindableEvent"),
	RandomMode = true,
	PlayedSongs = {},
	AvailableSongs = {},
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer

-- Créer un dossier personnel pour sauvegarder les données du joueur
local playerData = ReplicatedStorage:FindFirstChild("PlayerMusicData_" .. player.UserId)
if not playerData then
	playerData = Instance.new("Folder")
	playerData.Name = "PlayerMusicData_" .. player.UserId
	playerData.Parent = ReplicatedStorage

	local savedTime = Instance.new("NumberValue", playerData)
	savedTime.Name = "SavedTime"

	local savedSong = Instance.new("StringValue", playerData)
	savedSong.Name = "SavedSong"

	local savedIndex = Instance.new("IntValue", playerData)
	savedIndex.Name = "SavedIndex"
end

local savedTime = playerData.SavedTime
local savedSong = playerData.SavedSong
local savedIndex = playerData.SavedIndex

-- IMPORTANT : Créer le son dans ReplicatedStorage au lieu du script
local song = ReplicatedStorage:FindFirstChild("PlayerSound_" .. player.UserId)
if not song then
	song = Instance.new("Sound")
	song.Name = "PlayerSound_" .. player.UserId
	song.Parent = ReplicatedStorage
end

local gui = script.Parent
local container = gui.Frame.Container
local buttons = container.Buttons

-- ============================================================
-- HOOK SETTINGS PANEL
-- ============================================================
-- On lit les attributs écrits par le script Settings :
--   SettingMusicEnabled (bool)  → on/off
--   SettingMusicVolume  (0-100) → volume (% de 1.0)
-- Player.Volume est la valeur effective appliquée au son.
-- On garde aussi une "BaseVolume" = le volume voulu quand le son n'est pas mute.

local BaseVolume = DEFAULT_VOLUME

local function readVolumeAttribute()
	local v = player:GetAttribute("SettingMusicVolume")
	if v ~= nil then
		BaseVolume = math.clamp(tonumber(v) or 0, 0, 100) / 100
	end
end

local function applyMusicSettings()
	readVolumeAttribute()

	local enabled = player:GetAttribute("SettingMusicEnabled")
	if enabled == nil then enabled = true end

	Player.Volume = enabled and BaseVolume or 0

	-- Icône du bouton mute (même logique qu'avant)
	if buttons and buttons:FindFirstChild("Mute") then
		buttons.Mute.Icon.Image = Player.Volume == 0 and icons.Playing or icons.Muted
	end
end

-- Lecture initiale + écoute des changements (depuis le panel Settings)
applyMusicSettings()

player:GetAttributeChangedSignal("SettingMusicEnabled"):Connect(applyMusicSettings)
player:GetAttributeChangedSignal("SettingMusicVolume"):Connect(applyMusicSettings)

-- ============================================================

local function changeIndex(i)
	if Player.RandomMode then
		if #Player.PlayedSongs >= #Player.Songs then
			Player.PlayedSongs = {}
			Player.AvailableSongs = {}
			for index = 1, #Player.Songs do
				table.insert(Player.AvailableSongs, index)
			end
		end

		if #Player.AvailableSongs == 0 then
			for index = 1, #Player.Songs do
				local alreadyPlayed = false
				for _, playedIndex in ipairs(Player.PlayedSongs) do
					if playedIndex == index then
						alreadyPlayed = true
						break
					end
				end
				if not alreadyPlayed then
					table.insert(Player.AvailableSongs, index)
				end
			end
		end

		if #Player.AvailableSongs > 0 then
			local randomChoice = math.random(1, #Player.AvailableSongs)
			Player.CurrentIndex = Player.AvailableSongs[randomChoice]
			table.insert(Player.PlayedSongs, Player.CurrentIndex)
			table.remove(Player.AvailableSongs, randomChoice)
			savedIndex.Value = Player.CurrentIndex
		end
	else
		i = tonumber(i) or 1
		local ni = Player.CurrentIndex + i
		local sl = #Player.Songs
		if ni > sl then
			ni -= sl
		elseif ni < 1 then
			ni += sl
		end
		Player.CurrentIndex = ni
	end
end

local function fireNext()
	Player.PlayNext:Fire()
end

song.Ended:Connect(fireNext)
song.Stopped:Connect(fireNext)

-- MUTE : même effet visuel qu'avant, mais on passe par l'attribut pour être
-- synchronisé avec le toggle Music du panneau Settings.
buttons.Mute.MouseButton1Click:Connect(function()
	local current = player:GetAttribute("SettingMusicEnabled")
	if current == nil then current = true end
	player:SetAttribute("SettingMusicEnabled", not current)
	-- applyMusicSettings sera déclenché par l'AttributeChangedSignal ci-dessus
	-- et mettra à jour Player.Volume + l'icône.
end)

buttons.Next.MouseButton1Click:Connect(function()
	song:Stop()
end)

game:GetService("RunService").Heartbeat:Connect(function()
	container.Duration.Text = string.format("%i:%02i - %i:%02i",
		math.floor(song.TimePosition / 60), song.TimePosition % 60,
		math.floor(song.TimeLength / 60), song.TimeLength % 60
	)
	song.Playing = true
	song.Volume = Player.Volume

	if song.IsPlaying then
		savedTime.Value = song.TimePosition
		savedSong.Value = song.SoundId
		savedIndex.Value = Player.CurrentIndex
	end
end)

local musicFolder = script.Parent.Music

-- Charger les musiques
for _, asset in ipairs(musicFolder:GetChildren()) do
	if asset:IsA("Sound") then
		table.insert(Player.Songs, {
			Name = asset.Name,
			Id = asset.SoundId,
		})
	end
end

-- Initialiser le cache
for index = 1, #Player.Songs do
	table.insert(Player.AvailableSongs, index)
end

-- Restaurer l'état sauvegardé
if savedIndex.Value > 0 and savedIndex.Value <= #Player.Songs then
	Player.CurrentIndex = savedIndex.Value

	for i = 1, Player.CurrentIndex - 1 do
		table.insert(Player.PlayedSongs, i)
	end

	for index = 1, #Player.Songs do
		local alreadyPlayed = false
		for _, playedIndex in ipairs(Player.PlayedSongs) do
			if playedIndex == index then
				alreadyPlayed = true
				break
			end
		end
		if not alreadyPlayed and index ~= Player.CurrentIndex then
			table.insert(Player.AvailableSongs, index)
		end
	end
else
	if #Player.AvailableSongs > 0 then
		local randomChoice = math.random(1, #Player.AvailableSongs)
		Player.CurrentIndex = Player.AvailableSongs[randomChoice]
		table.insert(Player.PlayedSongs, Player.CurrentIndex)
		table.remove(Player.AvailableSongs, randomChoice)
		savedIndex.Value = Player.CurrentIndex
	end
end

-- Nettoyage quand le joueur quitte
player.AncestryChanged:Connect(function()
	if not player:IsDescendantOf(game) then
		if song then song:Destroy() end
		if playerData then playerData:Destroy() end
	end
end)

while true do
	local currentSong = Player.Songs[Player.CurrentIndex]
	song.SoundId = currentSong.Id

	if savedSong.Value == currentSong.Id and savedTime.Value > 0 then
		song.TimePosition = savedTime.Value
		savedTime.Value = 0
	end

	container.SongName.Text = currentSong.Name
	song:Play()
	Player.PlayNext.Event:Wait()
	changeIndex(1)
end