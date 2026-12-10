-- [PlayerCount154] refuse de s'installer si PlayerCount152 est encore là (deux compteurs = deux avis AFK)
local H = {}
local function sss() return game:GetService("ServerScriptService") end
function H.precheck(reverse)
	if reverse then return nil end
	local sps = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	if sss():FindFirstChild("PlayerCount152") or (sps and sps:FindFirstChild("PresenceIdle152")) then
		return "PlayerCount152 (l'ancienne version) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v152.PlayerCount152)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié. (L'historique est gardé : mêmes données.)"
	end
	return nil
end
function H.prepare(reverse)
	return { installed = sss():FindFirstChild("PlayerCount154") ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
