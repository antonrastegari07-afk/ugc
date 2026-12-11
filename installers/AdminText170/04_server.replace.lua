-- [AdminText170] ☑️ badge vérifié de l'expéditeur, joint à chaque bannière (byVerified).
--   Expéditeur sur ce serveur → lu directement. Sinon → demandé UNE fois à Roblox
--   (UserService, en arrière-plan) puis gardé en mémoire : la bannière part tout de suite.
local AT170 = { ver = {}, asked = {} }
function AT170.verified(uid)
	uid = math.floor(tonumber(uid) or 0)
	if uid <= 0 then return nil end
	local p = Players:GetPlayerByUserId(uid)
	if p then
		AT170.ver[uid] = (p.HasVerifiedBadge == true)
		return AT170.ver[uid]
	end
	if AT170.ver[uid] ~= nil then return AT170.ver[uid] end
	if not AT170.asked[uid] then
		AT170.asked[uid] = true
		task.spawn(function()
			local ok, res = pcall(function()
				return game:GetService("UserService"):GetUserInfosByUserIdsAsync({ uid })
			end)
			if ok and type(res) == "table" and type(res[1]) == "table" then
				AT170.ver[uid] = (res[1].HasVerifiedBadge == true)
			end
		end)
	end
	return nil
end

local function fireBanner(payload, target)
	if type(payload) == "table" and payload.byVerified == nil then
		payload.byVerified = AT170.verified(payload.by)   -- [AdminText170]
	end
	if target then