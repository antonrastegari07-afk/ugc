		COLORS.TURQUOISE_DARK = Color3.fromRGB(40, 130, 220)
	end
end

--==============================================================================
--  🎛️ LOOK "SETTINGS" (entre-deux : ton menu Gift + ton menu Settings)
--     [GiftStyle v1] — INTERRUPTEUR
--
--     true  = bleu nuit du menu Settings, contours plus discrets,
--             boutons 3D qui s'enfoncent, petits textes gris en BuilderSans
--             (les titres et les boutons restent en FredokaOne)
--     false = EXACTEMENT le rendu d'avant (rien d'autre ne change)
--
--  ⚠️ Ça ne touche QUE l'apparence. Tailles, positions, étapes, achats,
--     remotes… tout est identique. Désinstaller l'installeur remet aussi
--     le script d'origine à l'octet près.
--==============================================================================
local SETTINGS_STYLE = true
--  Réglage fin (seulement si SETTINGS_STYLE = true) :
local SS = {
	PALETTE      = true,  -- couleurs bleu nuit / vert / rouge du menu Settings
	BUTTONS      = true,  -- boutons 3D (comme les boutons du menu Settings)
	SOFT_BORDERS = true,  -- contours gris plus transparents
	SUB_FONT     = true,  -- textes gris secondaires en BuilderSans
	PANEL_T      = 0.25,  -- transparence du fond (avant : 0.2, Settings : 0.3)
}
local SS_SUB_FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)

if SETTINGS_STYLE and SS.PALETTE then
	COLORS.BG_BLACK       = Color3.fromRGB(14, 16, 22)
	COLORS.BG_DARK        = Color3.fromRGB(21, 24, 32)
	COLORS.BG_MEDIUM      = Color3.fromRGB(33, 37, 49)
	COLORS.BG_LIGHT       = Color3.fromRGB(62, 67, 84)
	COLORS.BG_SELECTED    = Color3.fromRGB(32, 66, 108)
	COLORS.BG_DISABLED    = Color3.fromRGB(17, 19, 25)
	COLORS.BORDER_SUBTLE  = Color3.fromRGB(66, 72, 90)
	COLORS.BORDER_BRIGHT  = Color3.fromRGB(108, 117, 140)
	COLORS.TEXT_WHITE     = Color3.fromRGB(242, 243, 247)
	COLORS.TEXT_GREY      = Color3.fromRGB(150, 156, 170)
	COLORS.TEXT_DIM       = Color3.fromRGB(106, 112, 128)
	COLORS.GREEN          = Color3.fromRGB(48, 188, 88)
	COLORS.GREEN_DARK     = Color3.fromRGB(14, 112, 44)
	COLORS.GREEN_DIM      = Color3.fromRGB(44, 92, 62)
	COLORS.RED            = Color3.fromRGB(238, 68, 68)
	COLORS.RED_DARK       = Color3.fromRGB(150, 26, 34)
	COLORS.TURQUOISE      = Color3.fromRGB(82, 200, 245)
	COLORS.TURQUOISE_DARK = Color3.fromRGB(44, 128, 215)
end
