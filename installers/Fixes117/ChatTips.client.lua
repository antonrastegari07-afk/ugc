-- 💡 ChatTips — petits conseils dans le chat, de temps en temps   [Fixes117]
-- 100 % LOCAL : chaque joueur voit ses tips dans SON chat (aucun réseau, rien côté serveur).
-- Ordre mélangé, jamais deux fois le même tant que toute la liste n'est pas passée.
-- Pas de tip pendant un 1v1 (on attend la fin du combat).
-- 👉 Pour changer : la liste TIPS ci-dessous, INTERVAL (secondes), ENABLED.

local ENABLED  = true
local FIRST    = 120     -- 1er tip : 2 min après l'arrivée
local INTERVAL = 240     -- puis un tip toutes les 4 min
local COLOR    = Color3.fromRGB(120, 205, 255)
local PREFIX   = "💡 [TIP] "

if not ENABLED then return end

local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local StarterGui      = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local LP = Players.LocalPlayer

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

local function post(text)
	local msg = PREFIX .. text
	local ok = pcall(function()
		local channels = TextChatService:FindFirstChild("TextChannels")
		local general = channels and channels:FindFirstChild("RBXGeneral")
		if not general then error("no channel") end
		general:DisplaySystemMessage(string.format("<font color='rgb(%d,%d,%d)'>%s</font>",
			math.floor(COLOR.R * 255), math.floor(COLOR.G * 255), math.floor(COLOR.B * 255), msg))
	end)
	if not ok then
		pcall(function()
			StarterGui:SetCore("ChatMakeSystemMessage", { Text = msg, Color = COLOR, Font = Enum.Font.GothamBold })
		end)
	end
end

local bag = {}
local function nextTip()
	if #bag == 0 then
		for i = 1, #TIPS do bag[i] = i end
		for i = #bag, 2, -1 do local j = math.random(1, i); bag[i], bag[j] = bag[j], bag[i] end
	end
	local t = TIPS[table.remove(bag)]
	if type(t) == "function" then
		local ok, s = pcall(t)
		return ok and s or nil
	end
	return t
end

task.wait(FIRST)
while true do
	-- pas pendant un combat : on attend qu'il soit fini
	while LP:GetAttribute("InArena") == true do task.wait(5) end
	local t = nextTip()
	if t then post(t) end
	task.wait(INTERVAL)
end
