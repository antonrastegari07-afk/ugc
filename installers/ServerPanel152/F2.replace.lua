	-- [ServerPanel152] « ServerBrowserOverlay » (fond invisible du panel des serveurs) n'est plus une
	--   notification : sinon il passait AU-DESSUS du panel (devenu une fenêtre) et bloquait ses boutons.
	--   Il reste visible avec le panel grâce à KeepScreenGuis (fenêtre « Servers ») et va dans ControlScreenGuis.
	"AntiFlyTPGui", "DamagePopupContainer",