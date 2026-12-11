-- [AimAssist165] vérification avant installation : AimAssist164 (l'ancienne version) touche les MÊMES
-- lignes du WeaponController et crée le même module AimAssistFN → il doit être retiré d'abord.
local H = {}
local function src()
	local ws = game:GetService("ReplicatedStorage"):FindFirstChild("WeaponSystem")
	local s = ws and ws:FindFirstChild("WeaponController")
	if not s then return "" end
	local ok, v = pcall(function() return game:GetService("ScriptEditorService"):GetEditorSource(s) end)
	if ok and type(v) == "string" then return v end
	return s.Source
end
function H.precheck(reverse)
	if reverse then return nil end
	if string.find(src(), "[AimAssist164]", 1, true) then
		return "AimAssist164 (l'ancienne version de l'aide de visée) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v164.AimAssist164)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end
function H.prepare(reverse)
	return { installed = string.find(src(), "[AimAssist165]", 1, true) ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
