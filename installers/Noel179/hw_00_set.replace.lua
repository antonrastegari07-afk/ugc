-- [Noel179] produits du pass de Noël (lus dans sa config, même si son script n'a pas encore démarré)
local function xmasProduct(id)
	local m = game:GetService("ReplicatedStorage"):FindFirstChild("CHRISTMAS_EVENT_CONFIG")
	local ok, X = pcall(function() return m and require(m) end)
	local R = ok and type(X) == "table" and type(X.Robux) == "table" and X.Robux or {}
	for _, s in ipairs(R.SkipTier or {}) do if tonumber(s.ProductId) == id then return true end end
	return type(R.RerollQuest) == "table" and tonumber(R.RerollQuest.ProductId) == id
end
-- appelé par TON ProcessReceiptHandler (bloc fourni) ; nil = pas un produit de l'event
local function processReceipt(info)
