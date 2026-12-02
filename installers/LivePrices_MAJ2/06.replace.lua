playerGui.DescendantAdded:Connect(register)

-- 💎 [LivePrices v2] comme la fenêtre d'abonnement : le prix est RÉ-APPLIQUÉ toutes les 2 s
--    (si un bouton est recréé, rechargé ou réécrit, il reprend le bon prix tout seul)
--    + console : 1 ligne par bouton pour voir exactement ce que Roblox renvoie.
local known = {}   -- table NORMALE (pas « faible » : voir plus haut), nettoyée quand un bouton disparaît
local shownOnce = setmetatable({}, { __mode = "k" })
local function track(d)
	if d:IsA("TextLabel") and d:GetAttribute("LivePriceId") ~= nil then
		known[d] = true
		register(d)
	end
end
for _, d in ipairs(playerGui:GetDescendants()) do track(d) end
playerGui.DescendantAdded:Connect(track)
task.spawn(function()
	local n = 0
	while true do
		task.wait(2)
		n += 1
		if n % 8 == 0 then   -- toutes les 16 s : on revérifie qu'aucun bouton n'a été oublié
			for _, d in ipairs(playerGui:GetDescendants()) do
				if not known[d] then track(d) end
			end
		end
		local count = 0
		for label in pairs(known) do
			if not label:IsDescendantOf(playerGui) then
				known[label] = nil
			else
				count += 1
				local id = tonumber(label:GetAttribute("LivePriceId"))
				local kind = label:GetAttribute("LivePriceType")
				local key = tostring(kind) .. tostring(id)
				if cache[key] then
					apply(label, cache[key])
					if not shownOnce[label] then
						shownOnce[label] = true
						print(string.format("💎 [LivePrices] %s → %s %s : %s", label:GetFullName(), tostring(kind),
							tostring(id), label.Text))
					end
				else
					register(label)   -- pas encore de prix : on (re)demande
				end
			end
		end
		if n == 5 then print("💎 [LivePrices] " .. count .. " bouton(s) de prix suivis") end
	end
end)
