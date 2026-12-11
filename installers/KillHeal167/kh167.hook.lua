-- [KillHeal167] vérification avant installation : KillHeal164 (l'ancienne version) touche la MÊME ligne de
-- CombatServer et crée le même LocalScript KillHealFX → il doit être retiré d'abord.
local H = {}
local function src()
	local cs = game:GetService("ServerScriptService"):FindFirstChild("CombatSystem")
	local s = cs and cs:FindFirstChild("CombatServer")
	if not s then return "" end
	local ok, v = pcall(function() return game:GetService("ScriptEditorService"):GetEditorSource(s) end)
	if ok and type(v) == "string" then return v end
	return s.Source
end
function H.precheck(reverse)
	if reverse then return nil end
	if string.find(src(), "[KillHeal164]", 1, true) then
		return "KillHeal164 (l'ancienne version du soin au kill) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v164.KillHeal164)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end
function H.prepare(reverse)
	return { installed = string.find(src(), "[KillHeal167]", 1, true) ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
