--════════════════════════════════════════════════════════════════════════════
-- 🛡️ REMOTE GUARD   [AntiLag184]   (Script, ServerScriptService)
--   Filet de sécurité contre le FLOOD réseau : un tricheur qui envoie des milliers
--   de messages par seconde sur n'importe quel RemoteEvent (pour faire laguer ou
--   déconnecter tout le serveur) est retiré du serveur.
--
--   ⚖️ ZÉRO FAUX POSITIF : un vrai joueur, même en minigun avec tout le reste, envoie
--      au plus ~150 messages par seconde. Ici il faut :
--        • plus de 600 messages / s pendant 5 secondes D'AFFILÉE, ou
--        • plus de 6000 messages en UNE seconde.
--      Un gros lag réseau qui renvoie d'un coup les messages en retard ne déclenche rien
--      (une seule seconde chargée, jamais 5 de suite).
--   Rien n'est bloqué ni modifié pour les joueurs normaux. Pas de ban, pas de sauvegarde :
--   un simple « kick » (il peut revenir). Chaque cas est écrit dans la console serveur.
--   Aucune boucle : tout se fait quand un message arrive.
--   Couper : mets ENABLED = false.
--════════════════════════════════════════════════════════════════════════════
local ENABLED = true
local LIMIT_PER_SEC = 600
local STRIKES_TO_KICK = 5
local HARD_LIMIT = 6000

if not ENABLED then return end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local win = setmetatable({}, { __mode = "k" })      -- [player] = { t = début de la seconde, n = messages, s = secondes chargées d'affilée }
local kicked = setmetatable({}, { __mode = "k" })
local hooked = setmetatable({}, { __mode = "k" })   -- remotes déjà surveillés

local function onEvent(player)
	if typeof(player) ~= "Instance" or kicked[player] then return end
	local now = os.clock()
	local w = win[player]
	if not w then
		w = { t = now, n = 0, s = 0 }
		win[player] = w
	end
	if now - w.t >= 1 then
		-- seconde terminée : chargée ? (et collée à la précédente)
		if now - w.t < 2 and w.n > LIMIT_PER_SEC then w.s += 1 else w.s = 0 end
		w.t, w.n = now, 0
	end
	w.n += 1
	if w.n > HARD_LIMIT or w.s >= STRIKES_TO_KICK then
		kicked[player] = true
		warn(("[RemoteGuard184] %s (%d) retiré : flood réseau (%d messages cette seconde, %d secondes chargées d'affilée)")
			:format(player.Name, player.UserId, w.n, w.s))
		pcall(function() player:Kick("Disconnected: too many network requests.") end)
	end
end

local function hook(inst)
	if hooked[inst] then return end
	local cn = inst.ClassName
	if cn ~= "RemoteEvent" and cn ~= "UnreliableRemoteEvent" then return end
	hooked[inst] = true
	inst.OnServerEvent:Connect(onEvent)
end

for _, root in ipairs({ ReplicatedStorage, workspace, Players }) do
	for _, d in ipairs(root:GetDescendants()) do hook(d) end   -- une seule fois au démarrage
	root.DescendantAdded:Connect(hook)                         -- outils, armes, remotes créés plus tard
end

Players.PlayerRemoving:Connect(function(p)
	win[p] = nil
	kicked[p] = nil
end)
