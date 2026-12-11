-- [AimAssist167] vérification avant installation : AimAssist164 / 165 / 166 (anciennes versions) touchent
-- les MÊMES lignes du WeaponController → ils doivent être retirés d'abord.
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
	for _, old in ipairs({ { "AimAssist164", "v164" }, { "AimAssist165", "v165" }, { "AimAssist166", "v166" } }) do
		if string.find(src(), "[" .. old[1] .. "]", 1, true) then
			return old[1] .. " (une ancienne version de l'aide de visée) est installé.\n"
				.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_" .. old[2] .. "." .. old[1] .. ")(\"uninstall\")\n"
				.. "   puis relance cette commande. Rien n'a été modifié."
		end
	end
	return nil
end
function H.prepare(reverse)
	return { installed = string.find(src(), "[AimAssist167]", 1, true) ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
