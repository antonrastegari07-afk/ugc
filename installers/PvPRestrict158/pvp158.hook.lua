-- [PvPRestrict158] vérification avant installation : PvPRestrict152 (l'ancienne version) touche les MÊMES
-- lignes (anti fly/tp, arène, cross-server) et pose le même système → il doit être retiré d'abord.
local H = {}
function H.precheck(reverse)
	if reverse then return nil end
	local sss = game:GetService("ServerScriptService")
	local sps = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	if sss:FindFirstChild("PvPRestrict152") or (sps and sps:FindFirstChild("PvPRestrictNotice152")) then
		return "PvPRestrict152 (l'ancienne version) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v152.PvPRestrict152)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié. (Les données des joueurs sont gardées.)"
	end
	return nil
end
function H.prepare(reverse)
	return { installed = game:GetService("ServerScriptService"):FindFirstChild("PvPRestrict158") ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
