-- [ClientIdle167] clés faibles : un checkpoint sorti du streaming ne reste pas en mémoire
local touchedCheckpoints = setmetatable({}, { __mode = "k" })
local canPlayForPart = setmetatable({}, { __mode = "k" })