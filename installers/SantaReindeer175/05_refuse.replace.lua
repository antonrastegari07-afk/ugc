	tween(rec.light, 0.6, { Brightness = UI.LightBrightness, Range = UI.LightRange })
	rec.nearOn = nil   -- [SantaReindeer175] les effets d'approche se recalculent
end

local FLY_T = 2.0
local HOP_T = 0.6        -- [SantaReindeer175] 2 bonds de joie avant de s'envoler