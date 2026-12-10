-- [RevenueFix153] vérification avant installation : RevenueFix152 (ancienne version de ce correctif)
-- touche les MÊMES lignes du script ECONOMY STATS → il doit être retiré d'abord.
local H = {}
local function src()
	local s = game:GetService("ServerScriptService"):FindFirstChild("ECONOMY STATS")
	if not s then return "" end
	local ok, v = pcall(function() return game:GetService("ScriptEditorService"):GetEditorSource(s) end)
	if ok and type(v) == "string" then return v end
	return s.Source
end
function H.precheck(reverse)
	if reverse then return nil end
	if string.find(src(), "[RevenueFix152]", 1, true) then
		return "RevenueFix152 (l'ancienne version de ce correctif) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v152.RevenueFix152)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end
function H.prepare(reverse)
	return { installed = string.find(src(), "[RevenueFix153]", 1, true) ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
