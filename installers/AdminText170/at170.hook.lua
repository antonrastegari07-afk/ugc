-- [AdminText170] vérification avant installation : AdminText169 (l'ancienne version) touche les MÊMES lignes
-- (bannière d'ADMIN ABUSE — CLIENT et case texte d'Admin client) → il doit être retiré d'abord.
local H = {}
local function src()
	local f = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	local s = f and f:FindFirstChild("ADMIN ABUSE — CLIENT")
	if not s then return "" end
	local ok, v = pcall(function() return game:GetService("ScriptEditorService"):GetEditorSource(s) end)
	if ok and type(v) == "string" then return v end
	return s.Source
end
function H.precheck(reverse)
	if reverse then return nil end
	if string.find(src(), "[AdminText169]", 1, true) then
		return "AdminText169 (la version d'avant de la bannière) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v169.AdminText169)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end
function H.prepare(reverse)
	return { installed = string.find(src(), "[AdminText170]", 1, true) ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
