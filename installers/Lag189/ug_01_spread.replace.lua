local maxRow = 0
-- [Lag189] les ~120 cartes (~4 800 éléments) sont construites sur plusieurs images (~8 ms par image)
-- au lieu d'un seul bloc pendant la 1re seconde. Le shop est fermé à ce moment-là : rien ne change à l'écran.
local t189 = os.clock()
for gridIdx, ugc in ipairs(sortedItems) do
	if os.clock() - t189 > 0.008 then task.wait(); t189 = os.clock() end   -- [Lag189]
	local assetId   = ugc.AssetId
