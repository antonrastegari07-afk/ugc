-- [Fixes124] 💡 tips à jour, utiles et vérifiés dans le code (les anciens étaient faux :
--   le boost amis n'existe plus). Affichés au hasard, sans répétition.
local LOADING_TIPS = {
	"👥 Join our group to get +10% points forever, and unlock the Deagle in your PvP fights!",
	"🤝 Invite your friends! When a new friend joins from your invite, you BOTH get 3,000 points (up to 10 friends).",
	"📅 Come back every day! Your Daily Streak, Daily Rewards and Playtime Rewards give you more and more points.",
	"⭐ Roblox Premium members earn +10% points on everything they collect.",
	"🎡 Spin the wheel for FREE once every 24 hours for a chance to win big rewards!",
	"🏆 Reach the TOP 100 of the kills leaderboard to unlock the Mk47 Mutant!",
	"💬 Send us your feedback in Settings and get 1,000 points the first time!",
}
local tipBag = {}
local function nextTip()   -- [Fixes124] chaque tip une fois avant de recommencer (mélangé)
	if #tipBag == 0 then
		for i = 1, #LOADING_TIPS do tipBag[i] = i end
		for i = #tipBag, 2, -1 do local j = math.random(1, i); tipBag[i], tipBag[j] = tipBag[j], tipBag[i] end
	end
	return LOADING_TIPS[table.remove(tipBag)]
end
