local READY_WAIT    = 0.6    -- s : [Fixes137] attente max que l'arme soit prête (ses scripts lancés)
local ENTRY_EQUIP   = true   -- [Fixes141] en arrivant en PvP (TP) : ta dernière arme en main (false = non)
local REGIVE_WINDOW = 8      -- s : [Fixes141] le serveur redonne les armes juste après (streak, VIP) → on rééquipe
local lastWeapon = nil       -- [Fixes141] nom de la DERNIÈRE arme tenue en PvP (garde même en changeant de serveur)
pcall(function()
	local v = TeleportService:GetTeleportSetting("PvPLastWeapon")
	if type(v) == "string" and v ~= "" then lastWeapon = v end
end)
