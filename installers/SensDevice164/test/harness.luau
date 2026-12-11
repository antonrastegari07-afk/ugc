-- [SensDevice164] faux client : attributs joueur + serveur qui garde les réglages entre deux sessions
local SERVER = {}         -- sauvegarde DataStore simulée (clé → valeur)
local DEVICE = "PC"
local UserInputService = {}
local GuiService = {}
function GuiService:IsTenFootInterface() return DEVICE == "Console" end
local function setDevice(d)
	DEVICE = d
	UserInputService.TouchEnabled = d == "Mobile"; UserInputService.MouseEnabled = d == "PC"
end
local C = {LoadedAttribute = "SettingsLoaded"}
local defs = {SettingHipSensitivity = {default = 50, label = "Cam"}, SettingAimSensRel = {default = 60, label = "Aim"}}
local player, loaded, panelOpen, held, snapshot, pending, pendingCount, applyingPreset
--@@EXTRA
local function newSession(dev, serverLoads)
	setDevice(dev)
	player = {attrs = {}}
	function player:GetAttribute(k) return self.attrs[k] end
	function player:SetAttribute(k, v) self.attrs[k] = v end
	loaded, panelOpen, held, snapshot, pending, pendingCount, applyingPreset = false, false, {}, {}, {}, 0, false
	if serverLoads ~= false then   -- Settings.apply : toutes les clés du schéma
		for _, k in ipairs({"SettingHipSensitivity","SettingAimSensRel","SettingAimSensitivity",
			"SettingHipPC","SettingHipMobile","SettingHipConsole","SettingRelPC","SettingRelMobile","SettingRelConsole"}) do
			local def = ({SettingHipSensitivity = 50, SettingAimSensRel = 100, SettingAimSensitivity = 50})[k] or 0
			player.attrs[k] = SERVER[k] ~= nil and SERVER[k] or def
		end
		player.attrs.SettingsLoaded = true
	end
end
local function flush() for k, box in pairs(pending) do SERVER[k] = box[1] end pending, pendingCount = {}, 0 end
local function refreshDirty() end
--@@CORE
local function doLoad()
	loaded = true
--@@LOAD
	panelOpen = wasOpen
	local n = 0; for _ in pairs(pending) do n += 1 end
	flush()
	return n
end
local function openPanel()
	panelOpen = true; held = {}; snapshot = {}
	for key in pairs(defs) do snapshot[key] = player:GetAttribute(key) end
	for key in pairs(EXTRA) do snapshot[key] = player:GetAttribute(key) end
end
local P, F = 0, 0
local function check(n, ok, info) if ok then P += 1 else F += 1 end print((ok and "PASS " or "FAIL ") .. n .. "  " .. (info or "")) end
local function hip() return player:GetAttribute("SettingHipSensitivity") end
local function rel() return player:GetAttribute("SettingAimSensRel") end

-- Ancien joueur : une seule sensi commune (hip 70, rel 80), jamais de case par appareil
SERVER.SettingHipSensitivity, SERVER.SettingAimSensRel = 70, 80
-- 1) PC (1re fois avec la mise à jour) : garde 70/80 et les copie dans la case PC
newSession("PC"); doLoad()
check("PC 1re fois : garde la sensi", hip() == 70 and rel() == 80)
check("PC 1re fois : copiée dans la case PC", SERVER.SettingHipPC == 70 and SERVER.SettingRelPC == 80)
-- 2) Mobile 1re fois : copie la sensi PC
newSession("Mobile"); doLoad()
check("mobile 1re fois : copie la sensi PC", hip() == 70 and rel() == 80 and SERVER.SettingHipMobile == 70)
-- 3) Sur mobile, il change sa sensi (panneau + Save)
openPanel(); setValue("SettingHipSensitivity", 30, true); setValue("SettingAimSensRel", 50, true); save(); panelOpen = false; flush()
check("mobile modifié → case mobile", SERVER.SettingHipMobile == 30 and SERVER.SettingRelMobile == 50)
check("case PC intacte", SERVER.SettingHipPC == 70 and SERVER.SettingRelPC == 80)
check("visée absolue recalculée", player:GetAttribute("SettingAimSensitivity") == 15)
-- 4) Retour sur PC : retrouve 70/80 (et pas 30/50)
newSession("PC"); doLoad()
check("retour PC : sensi PC", hip() == 70 and rel() == 80, hip() .. "/" .. rel())
check("retour PC : visée absolue = 56", player:GetAttribute("SettingAimSensitivity") == 56, tostring(player:GetAttribute("SettingAimSensitivity")))
-- 5) Re-mobile : retrouve 30/50
newSession("Mobile"); doLoad()
check("retour mobile : sensi mobile", hip() == 30 and rel() == 50)
-- 6) Panneau ouvert, il bouge la sensi puis ANNULE → tout revient, rien n'est envoyé
openPanel(); setValue("SettingHipSensitivity", 90, true); discard(); panelOpen = false; flush()
check("annuler : sensi revient", hip() == 30 and player:GetAttribute("SettingHipMobile") == 30 and SERVER.SettingHipMobile == 30)
-- 7) Console 1re fois : copie la dernière (mobile 30/50)
newSession("Console"); doLoad()
check("console 1re fois : copie la dernière", hip() == 30 and SERVER.SettingHipConsole == 30 and SERVER.SettingRelConsole == 50)
-- 8) Sauvegarde jamais reçue (serveur lent) : on n'écrase RIEN
local before = SERVER.SettingHipPC
newSession("PC", false); doLoad(); flush()
check("sauvegarde non reçue : aucune écriture", SERVER.SettingHipPC == before and SERVER.SettingHipSensitivity == 30)
-- 9) Rien ne change → aucun envoi au serveur (0 write inutile)
newSession("Mobile"); local n = doLoad()
check("chargement sans changement : 0 envoi", n == 0, tostring(n))
print(string.format("== %d PASS / %d FAIL", P, F))
