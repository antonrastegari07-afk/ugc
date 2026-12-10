-- [PlayerCount154] 💤 STATUT AFK FIABLE (compteur de l'admin panel + sécurité des panneaux pub)
--
--  Règle : AFK = aucune VRAIE action depuis 2 min, ou arrivé par un reload AFK sans vraie action depuis.
--  « AFK jusqu'à preuve du contraire » : c'est le SERVEUR qui met AFK à l'arrivée d'un reload ; ce script
--  le repasse « actif » seulement après une vraie action.
--
--  ✅ VRAIE action : touche, clic, doigt sur l'écran, molette, bouton de manette, stick poussé franchement,
--     souris bougée d'au moins 30 px.
--  ❌ NE COMPTE PAS : le focus de la fenêtre qui revient, un micro-mouvement de souris, un stick qui
--     « dérive », les capteurs du téléphone (gyroscope, accéléromètre).
--  🛡️ Contrôles en plus :
--     • Roblox lui-même dit « inactif » (Player.Idled) → AFK, même si on a cru voir une action ;
--     • téléphone / tablette : app mise en arrière-plan → AFK tout de suite (l'app peut être gelée ensuite,
--       elle n'aurait plus le temps de prévenir) ;
--     • le serveur et ce script se recalent tout seuls si un message s'est croisé avec un autre.
--  ⚡ Aucune boucle : un seul minuteur, reprogrammé. Au plus 1 message par changement d'état.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local IDLE_AFTER = 120        -- s sans vraie action → AFK
local MOUSE_PROOF = 30        -- px de souris (sur 1,5 s max) pour compter comme une vraie action
local SEND_GAP = 2.2          -- s entre 2 messages (le serveur accepte 1 changement / 2 s)

local player = Players.LocalPlayer
local event = ReplicatedStorage:WaitForChild("PresenceIdle", 120)
if not event then return end

local idle = nil              -- nil = pas encore su (on suit le serveur) ; true / false = notre avis
local lastProof = nil         -- dernière vraie action (os.clock)
local startedAt = os.clock()

-- ── envoi au serveur : seulement si son avis est différent du nôtre (recalage automatique) ──
local lastSend, sendQueued = -math.huge, false
local function sync()
	if idle == nil then return end
	local serverIdle = player:GetAttribute("IdleAFK") == true
	if serverIdle == idle then return end
	local wait = lastSend + SEND_GAP - os.clock()
	if wait > 0 then
		if not sendQueued then
			sendQueued = true
			task.delay(wait, function() sendQueued = false; sync() end)
		end
		return
	end
	lastSend = os.clock()
	event:FireServer(idle)
end
player:GetAttributeChangedSignal("IdleAFK"):Connect(sync)

local function setIdle(v)
	if idle == v then return end
	idle = v
	sync()
end

-- ── minuteur unique : AFK quand IDLE_AFTER s se sont passées sans vraie action ──
local timerToken = 0
local function arm()
	timerToken += 1
	local my = timerToken
	local since = lastProof or startedAt
	task.delay(math.max(0.5, IDLE_AFTER - (os.clock() - since)), function()
		if my ~= timerToken then return end
		if os.clock() - (lastProof or startedAt) >= IDLE_AFTER - 0.5 then setIdle(true) else arm() end
	end)
end

local function proof()
	lastProof = os.clock()
	setIdle(false)
	arm()
end

-- ── VRAIES actions seulement ──
local UIT = Enum.UserInputType
local function isGamepad(t) return t.Name:sub(1, 7) == "Gamepad" end
local mouseAcc, mouseAt, mousePos = 0, 0, nil

UserInputService.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == UIT.Keyboard or t == UIT.MouseButton1 or t == UIT.MouseButton2 or t == UIT.MouseButton3
		or t == UIT.Touch then
		proof()
	elseif isGamepad(t) and input.KeyCode ~= Enum.KeyCode.Thumbstick1 and input.KeyCode ~= Enum.KeyCode.Thumbstick2 then
		proof()
	end
	-- UIT.Focus (la fenêtre reprend le focus), TextInput, capteurs… : ignorés
end)

UserInputService.InputChanged:Connect(function(input)
	local t = input.UserInputType
	if t == UIT.MouseWheel or t == UIT.Touch then
		proof()
	elseif t == UIT.MouseMovement then
		-- Delta (souris bloquée au centre) ou écart de position (souris libre) ; le 1er événement après
		-- 1,5 s de calme ne compte pas (un « saut » au retour du focus n'est pas une preuve)
		local now = os.clock()
		local pos = Vector2.new(input.Position.X, input.Position.Y)
		if now - mouseAt > 1.5 then mouseAcc = 0; mousePos = nil end
		local d = input.Delta.Magnitude
		if mousePos then d = math.max(d, (pos - mousePos).Magnitude) else d = 0 end
		mousePos, mouseAt = pos, now
		mouseAcc += d
		if mouseAcc >= MOUSE_PROOF then mouseAcc = 0; proof() end
	elseif isGamepad(t) then
		local k = input.KeyCode
		if (k == Enum.KeyCode.Thumbstick1 or k == Enum.KeyCode.Thumbstick2) and input.Position.Magnitude > 0.6 then
			proof()
		elseif (k == Enum.KeyCode.ButtonL2 or k == Enum.KeyCode.ButtonR2) and input.Position.Z > 0.6 then
			proof()
		end
	end
end)

-- 🛡️ Roblox dit « inactif depuis ~2 min » : on le croit si notre dernière action date de plus de 30 s
player.Idled:Connect(function()
	if lastProof == nil or os.clock() - lastProof > 30 then
		timerToken += 1
		setIdle(true)
	end
end)

-- 📱 téléphone / tablette : app en arrière-plan → AFK tout de suite (l'app peut être gelée juste après)
UserInputService.WindowFocusReleased:Connect(function()
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		timerToken += 1
		setIdle(true)
	end
end)
UserInputService.WindowFocused:Connect(function()
	if idle == true then return end   -- il faudra une vraie action pour repasser « actif »
	arm()
end)

arm()
