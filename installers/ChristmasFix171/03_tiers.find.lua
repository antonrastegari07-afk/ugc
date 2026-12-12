C.Tiers = {
	{ Id = "t1",  Cost = 7000000000000000,  Name = "5,000 Points",       Icon = "💎", Image = ICONS.points, Rarity = "common",
		Reward = { Kind = "points", Amount = 0 } },
	{ Id = "t2",  Cost = 1000000000000000, Name = "1 Free Spin",        Icon = "🎡", Image = ICONS.spins, Rarity = "common",
		Reward = { Kind = "spins", Amount = 0 } },
	{ Id = "t3",  Cost = 1400000000000000, Name = "x2 Boost (30 min)",  Icon = "⚡", Image = ICONS.boost2, Rarity = "rare",
		Reward = { Kind = "boost", Mult = 0, Duration = 0 } },
	{ Id = "t4",  Cost = 1700000000000000, Name = "10,000 Points",      Icon = "💎", Image = ICONS.points, Rarity = "rare",
		Reward = { Kind = "points", Amount = 0 } },
	{ Id = "t5",  Cost = 2000000000000000, Name = "2 Free Spins",       Icon = "🎡", Image = ICONS.spins, Rarity = "epic",
		Reward = { Kind = "spins", Amount = 0 } },
	{ Id = "t6",  Cost = 2200000000000000, Name = "x5 Boost (30 min)",  Icon = "⚡", Image = ICONS.boost5, Rarity = "epic",
		Reward = { Kind = "boost", Mult = 0, Duration = 0 } },
	{ Id = "t7",  Cost = 2500000000000000, Name = "20,000 Points",      Icon = "💎", Image = ICONS.points, Rarity = "epic",
		Reward = { Kind = "points", Amount = 0 } },
	{ Id = "t8",  Cost = 2800000000000000, Name = "4 Free Spins",       Icon = "🎡", Image = ICONS.spins, Rarity = "legendary",
		Reward = { Kind = "spins", Amount = 0 } },
	{ Id = "t9",  Cost = 3200000000000000, Name = "x10 Boost (1 hour)", Icon = "⚡", Image = ICONS.boost10, Rarity = "legendary",
		Reward = { Kind = "boost", Mult = 0, Duration = 0 } },
	-- 🎁 LE DERNIER PALIER : ton futur outil de Noël
	--    1) mets ton Tool dans ServerStorage ▸ ChristmasEventTools (crée le dossier), nom exact = Tool ci-dessous
	--    2) change Name / Image si tu veux (Image = l'icône de ton outil)
	--    Tant que le Tool n'est pas là : carte « COMING SOON », non achetable (vérifié par le serveur).
	{ Id = "t10", Cost = 5500, Name = "Christmas Mystery Tool", Icon = "🎁", Image = "", Rarity = "mythic",
		Reward = { Kind = "tool", Tool = "ChristmasMysteryTool" } },
}
-- Total : 23 000 coins. Un joueur qui fait ses dailies + hebdos + les zones presque chaque jour
-- finit en ~10 jours (l'event dure 21 jours) ; un joueur plus tranquille arrive vers le palier 7-8.
