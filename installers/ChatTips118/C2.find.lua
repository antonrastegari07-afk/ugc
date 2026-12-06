-- armes permanentes de la streak (lues dans StreakRewardsConfig : suivent tes changements)
local function streakTip()
	local m = RS:FindFirstChild("StreakRewardsConfig")
	local ok, C = pcall(function() return m and require(m) end)
	local list = {}
	if ok and type(C) == "table" and type(C.Rewards) == "table" then
		for day, r in pairs(C.Rewards) do
			if type(day) == "number" and type(r) == "table" and r.type == "perm" and r.kind == "gun" then
				table.insert(list, { day = day, name = (tostring(r.label or r.toolName or "?"):gsub("%s*%(Permanent%)", "")) })
			end
		end
	end
	table.sort(list, function(a, b) return a.day < b.day end)
	if #list == 0 then
		return "Join every day to grow your Daily Streak: free points, spins, boosts and weapons!"
	end
	local parts = {}
	for _, g in ipairs(list) do table.insert(parts, g.name .. " (day " .. g.day .. ")") end
	return "Join every day to grow your Daily Streak! Some weapons are yours FOREVER: " .. table.concat(parts, ", ") .. "."
end

local TIPS = {
	"Invite your friends! When a NEW friend joins from your invite, you BOTH get 3,000 points (up to 10 friends).",
	streakTip,
	"You get a FREE spin every 24 hours. Don't forget to spin!",
	"Be in the TOP 100 of the Kill Leaderboard to get the Mk47 Mutant in every 1v1 fight!",
	"Join our group to get the Deagle in your 1v1 fights!",
	"Join our Discord: a secret code there gives you 10,000 points!",
	"Send us your feedback in the game and get 1,000 points!",
	"Open Settings to change the sky, the music, your tracers and more!",
	"In a 1v1, press B (or the VIEW button on mobile) to switch between first person and shoulder view.",
	"On PC, press V to inspect the Honey Badger, the Barrett M82A1 and the Mk47 Mutant.",
	"The Regen Coil heals you super fast while you hold it!",
}
