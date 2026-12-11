-- [SubPrice167] vérification avant installation : SubPrice166 (l'ancienne version) touche les MÊMES lignes
-- (ProductCatalog, GIFT_CONFIG, SubscriptionPopup) → il doit être retiré d'abord.
local H = {}
local function src()
	local s = game:GetService("ReplicatedStorage"):FindFirstChild("ProductCatalog")
	if not s then return "" end
	local ok, v = pcall(function() return game:GetService("ScriptEditorService"):GetEditorSource(s) end)
	if ok and type(v) == "string" then return v end
	return s.Source
end
function H.precheck(reverse)
	if reverse then return nil end
	if string.find(src(), "[SubPrice166]", 1, true) then
		return "SubPrice166 (l'ancienne version des prix d'abonnement) est installé.\n"
			.. "   Retire-le d'abord :  require(game.ServerStorage.INSTALLERS_v166.SubPrice166)(\"uninstall\")\n"
			.. "   puis relance cette commande. Rien n'a été modifié."
	end
	return nil
end
function H.prepare(reverse)
	return { installed = string.find(src(), "[SubPrice167]", 1, true) ~= nil, lines = {} }
end
function H.apply() return {} end
function H.revert() return {} end
return H
