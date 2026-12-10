-- [PvPRestrict152] la sortie d'arène devient une fonction nommée → utilisable par le serveur (_G.ForceExitArena)
local function pvpExitHandler(player)
	print("🔴 Requête de sortie d'arène reçue de " .. player.Name)