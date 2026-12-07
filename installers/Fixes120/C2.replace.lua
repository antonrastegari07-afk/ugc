-- [Fixes120] tip du join tiré AU HASARD (plus toujours le même)
local firstI = math.random(1, #TIPS)
local firstTip = TIPS[firstI]
if type(firstTip) == "function" then
	local okT, sT = pcall(firstTip)
	firstTip = okT and sT or nil
end
if firstTip then post(firstTip) end
otherMsg = false
-- 1er tour sans le tip qu'on vient de montrer
bag = {}
for i = 1, #TIPS do if i ~= firstI then bag[#bag + 1] = i end end
