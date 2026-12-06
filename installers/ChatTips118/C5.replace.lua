task.wait(FIRST)
-- [ChatTips118] anti-spam : un nouveau tip seulement si un AUTRE message est passé dans le chat
-- depuis le dernier tip (sinon on attend). Nos tips ne comptent pas.
local otherMsg = false
pcall(function()
	TextChatService.MessageReceived:Connect(function(m)
		local txt = m and m.Text or ""
		if m.TextSource ~= nil or not string.find(txt, PREFIX, 1, true) then otherMsg = true end
	end)
end)
local function watchChat(p) p.Chatted:Connect(function() otherMsg = true end) end   -- ancien chat
for _, p in ipairs(Players:GetPlayers()) do watchChat(p) end
Players.PlayerAdded:Connect(watchChat)
-- [ChatTips118] au join : le tip du groupe (on attend que le chat soit prêt, 20 s max)
for _ = 1, 20 do
	local ch = TextChatService:FindFirstChild("TextChannels")
	if ch and ch:FindFirstChild("RBXGeneral") then break end
	task.wait(1)
end
post(JOIN_TIP)
otherMsg = false
-- 1er tour sans le tip du groupe (il vient d'être montré)
bag = {}
for i = 2, #TIPS do bag[#bag + 1] = i end
for i = #bag, 2, -1 do local j = math.random(1, i); bag[i], bag[j] = bag[j], bag[i] end
task.wait(INTERVAL)
