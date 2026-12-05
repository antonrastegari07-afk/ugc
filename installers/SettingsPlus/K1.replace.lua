C.PerfCustomDesc  = "Custom: you changed the advanced settings below."

-- 🎵 [SettingsPlus v1] STYLES DE MUSIQUE (Settings > Audio > Music Style)
--    where = "gui"       → dossier dans StarterGui > Music Player
--    where = "workspace" → dossier dans Workspace
--    Ajoute / retire une ligne pour proposer un autre dossier de musiques.
C.MusicStyles = {
	{ value = 0, name = "Christmas", icon = "🎄", where = "gui",       folder = "Music" },
	{ value = 1, name = "Chill",     icon = "🎵", where = "workspace", folder = "music avant" },
}
local musicStyleOptions = {}
for _, s in ipairs(C.MusicStyles) do
	table.insert(musicStyleOptions, { value = s.value, name = s.name, icon = s.icon })
end
