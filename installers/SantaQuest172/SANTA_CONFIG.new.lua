--[[
	🎅 SANTA_CONFIG — les quêtes de Noël de Santa Claus   [SantaQuest172]
	📍 ServerScriptService ▸ SantaQuest ▸ SANTA_CONFIG   (ModuleScript)

	Même système que les quêtes de Jack (JackQuest) à Halloween :
	  1) 🎁 LA HOTTE DE SANTA : Santa te prête sa hotte (sur ton dos). Tu ramasses les cadeaux qui brillent
	     autour de lui ; hotte pleine → tu viens la vider (bouton « Give Gifts » à côté de Santa).
	  2) 🦌 LES 6 RENNES PERDUS : ils se sont enfuis. Retrouve-les tous → Santa illumine le grand sapin.

	🔒 Ce module reste côté SERVEUR : les joueurs ne lisent rien à l'avance.
	🗓️ Les quêtes n'existent que pendant le pass de Noël (CHRISTMAS_EVENT_CONFIG : StartUTC → EndUTC).
	🖼️ TES MODÈLES (facultatif, sinon des modèles simples sont dessinés en jeu) :
	     ServerScriptService ▸ SantaQuest ▸ Assets ▸ Gifts     (Folder : un ou plusieurs Models de cadeaux)
	     ServerScriptService ▸ SantaQuest ▸ Assets ▸ Reindeer  (un Model de renne)
	     La hotte : ServerStorage ▸ « Santa (ancien) » ▸ « SANTA bag » (Settings ▸ SackPath)
	📍 Les 6 cachettes des rennes : Workspace ▸ SantaQuest_ReindeerSpots ▸ Reindeer1 … Reindeer6
	     (6 petites Parts posées par l'installeur autour de Santa : DÉPLACE-LES dans tes cachettes)
	⚠️ Ne change jamais un Id une fois l'event lancé (c'est la clé de sauvegarde).
--]]

local C = {}

C.Enabled = true

-- 🧪 Testeurs : ils voient les quêtes même si Enabled = false (et en Studio)
C.TestUserIds = {
	11017023724,
	10420404767,
	8456613930,
	3203521470,
}
function C.HasTesters() return #C.TestUserIds > 0 end
function C.IsTester(userId)
	for _, id in ipairs(C.TestUserIds) do
		if id == userId then return true end
	end
	return false
end

C.Settings = {
	Debug = false,                 -- messages 🎅 [Santa] dans l'Output (serveur)
	-- 🧍 comment reconnaître Santa dans le monde (le même que NPC_DIALOG_CONFIG ▸ Profiles.SantaClaus.Match)
	SantaMatch = { Name = "Santa Claus", Attribute = "SantaClaus" },
	-- 🛡️ sécurité (tout est vérifié par le serveur)
	PickupRadius = 14,            -- distance max (studs) entre toi et un renne pour le ramener
	TurninRadius = 30,            -- distance max de Santa pour rendre la quête
	MaxSpeed = 140,               -- plus rapide (studs/s) = téléportation → ramassage refusé 3 s
	-- 🎒 la hotte que Santa te prête (sur ton dos)
	SackPath = { "ServerStorage", "Santa (ancien)", "SANTA bag" },
	SackHeight = 2.6,             -- hauteur de la hotte sur ton dos (studs)
	-- 🧪 Studio : chaque Play repart de zéro (le vrai DataStore n'est jamais touché) ; _G.SantaReset() pour recommencer
	StudioFreshStart = true,
	StudioMemoryFallback = true,
}

C.Steps = {
	-- 🎁 1. LA HOTTE DE SANTA
	{
		Id = "gifts",
		Type = "gifts",
		Title = "Santa's Sack",
		Reward = { Points = nil, Coins = 1500, Label = "1500 Christmas Coins" },
		Gifts = {
			Goal = 300,                -- cadeaux à rapporter à Santa au total
			SackSize = 30,             -- la hotte en contient … → 10 allers-retours
			OnGround = 8,              -- cadeaux visibles en même temps autour de Santa
			RadiusMin = 12,            -- distance autour du Santa le plus proche (studs)
			RadiusMax = 55,
			PickupRadius = 10,         -- distance max pour ramasser (vérifiée par le serveur)
		},
		-- {TOTAL} = cadeaux à rapporter, {TARGET} = taille de la hotte (ce voyage),
		-- {FOUND} = dans ta hotte, {COUNT} = déjà rapportés, {LEFT} = il en reste, {NAME} = ton nom
		Lines = {
			Offer = {
				"[wrong]Oh no, oh no... {NAME}! Look at this mess!",
				"My sleigh hit a bump and my presents fell out EVERYWHERE!",
				"[sack]Take my sack! It holds <font color=\"#FFD25A\">{TARGET} presents</font>.",
				"Fill it up and bring it back to me. I need <font color=\"#FFD25A\">{TOTAL} presents</font> for the kids!",
			},
			Accept = "Give me the sack!",
			Decline = "Maybe later.",
			Pending = {
				{ "Your sack: <font color=\"#FFD25A\">{FOUND} / {TARGET}</font>. I have {COUNT} of {TOTAL} presents.",
					"Pick up the glowing presents around me. When the sack is full, bring it back!" },
				{ "[think]{COUNT} of {TOTAL} presents so far... the elves will be proud!",
					"When the sack is full, come next to me and press <font color=\"#FFD25A\">Give Gifts</font>." },
			},
			Turnin = {
				"[hoho]{TOTAL} PRESENTS! My sack is full again! Ho ho ho!",
				"You're the best helper at the North Pole, {NAME}!",
			},
			After = {
				"[laugh]Now every kid gets a present this year.",
				"Thank you SO much. This one is for you!",
			},
		},
		Replies = { AskActive = "About your sack...", Turnin = "Here are all the presents!" },
		Hints = {
			"Look for presents that glow and sparkle. They're always close to me!",
			"Your sack shows how full it is. When it's full, come back to me.",
			"Next to me, the button says Give Gifts when your sack is full.",
		},
	},

	-- 🦌 2. LES 6 RENNES PERDUS (finale : le grand sapin s'illumine)
	{
		Id = "reindeer",
		Type = "reindeer",
		Title = "The Lost Reindeer",
		Cinematic = "TreeLights",              -- la cinématique quand on rend la quête
		Reward = { Points = nil, Coins = 2500, Label = "2500 Christmas Coins" },
		-- 6 rennes (un par cachette ▸ Reindeer1…Reindeer6). Icon = emoji affiché quand tu le retrouves.
		Reindeer = {
			{ Name = "Dasher", Icon = "🦌" },
			{ Name = "Dancer", Icon = "💃" },
			{ Name = "Prancer", Icon = "✨" },
			{ Name = "Vixen", Icon = "❄️" },
			{ Name = "Comet", Icon = "☄️" },
			{ Name = "Cupid", Icon = "💝" },
		},
		-- 🎄 le sapin qui s'illumine : le plus proche de Santa dont le nom contient un de ces mots
		--    (ou mets le tag « SantaTree » sur ton sapin avec le Tag Editor de Studio : c'est alors lui, sans hésiter)
	Tree = { Names = { "Christmas_Tree_047", "Christmas_Tree_053", "Christmas_Tree", "Christmas Tree", "PineTree" },
		MaxDistance = 220, MinHeight = 12 },
		Lines = {
			Offer = {
				"[think]Psst... {NAME}. Can I tell you a secret?",
				"[wrong]My SIX reindeer ran off last night! They got scared by the fireworks...",
				"Without them, my sleigh can't fly. And the big tree stays dark!",
				"[point]They're hiding all over the map. Can you find them?",
			},
			Accept = "I'll find them!",
			Decline = "Maybe later.",
			Pending = {
				{ "You found <font color=\"#FFD25A\">{FOUND} of {TOTAL}</font> reindeer.",
					"They glow a little. [pause]Look around!" },
				{ "[think]{FOUND} of {TOTAL}... I can almost hear their bells!",
					"Keep looking. They sparkle a little!" },
			},
			Turnin = {
				"[hoho]ALL SIX REINDEER! You found them all!",
				"Now step back, {NAME}... [pause]watch the big tree!",
			},
			After = {
				"[laugh]Ho ho ho! LOOK at those lights!",
				"You saved Christmas, {NAME}!",
				"Thank you SO much for helping me. This is for you!",
			},
		},
		Hints = {
			"Reindeer love quiet corners. Check the edges of the islands!",
			"They glow a little. Look for the golden sparkles!",
			"Look up too! Reindeer can climb higher than you think.",
		},
	},
}

-- 📝 ce que Santa dit quand toute la chaîne est finie
C.Finished = {
	"You already saved Christmas, {NAME}! The big tree will shine all night.",
}

return C
