---------------------------------------------------------------------
-- 🌓 DAY / NIGHT (sauvegardé maintenant)
---------------------------------------------------------------------
local dayObjects, nightObjects = {}, {}
for _, obj in ipairs(Lighting:GetChildren()) do
	local n = obj.Name:lower()
	if n == "day" then table.insert(dayObjects, obj)
	elseif n == "night" then table.insert(nightObjects, obj) end
end
local envStorage = new("Folder", { Name = "_EnvStorage" }, playerGui)
appliers.SettingNight = function(isNight)
	local env = (isNight == true) and "night" or "day"
	for _, pair in ipairs({ { dayObjects, "day" }, { nightObjects, "night" } }) do
		for _, obj in ipairs(pair[1]) do
			local active = env == pair[2]
			if obj:IsA("Sky") or obj:IsA("Atmosphere") then
				obj.Parent = active and Lighting or envStorage
			else
				pcall(function() obj.Enabled = active end)
			end
		end
	end
end
appliers.SettingNight(get("SettingNight"))
