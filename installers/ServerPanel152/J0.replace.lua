local DEPTH3D = 4
-- [ServerPanel152] 🔊 sons + texte d'état des boutons Join (les cartes sont des COPIES du gabarit :
--   le script global des clics les ignorait, car la copie garde l'attribut « déjà branché »).
local JoinUI = {
	CLICK = "Sound4",   -- même son de clic que tous les boutons (clickguibutton sound)
	-- (le son de SURVOL vient déjà du script global « all boutoon sounds », copies comprises)
	TEXT = { joining = "Joining...", teleport = "Teleporting...", full = "Server Full", wait = "Wait...",
		closed = "Server Closed", failed = "Try Again", restricted = "PvP Restricted" },
	current = nil,      -- { show = function(state) } du bouton en cours
}
function JoinUI.play(name)
	local s = game:GetService("SoundService"):FindFirstChild(name)
	if s and s:IsA("Sound") then s:Play() end
end
