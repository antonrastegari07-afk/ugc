-- [ChristmasFix171] paliers = ceux d'Halloween, coûts ~15 % plus élevés (mêmes Id, mêmes récompenses)
C.Tiers = {
	{ Id = "t1",  Cost = 800,  Name = "5,000 Points",       Icon = "💎", Image = ICONS.points, Rarity = "common",
		Reward = { Kind = "points", Amount = 5000 } },
	{ Id = "t2",  Cost = 1150, Name = "1 Free Spin",        Icon = "🎡", Image = ICONS.spins, Rarity = "common",
		Reward = { Kind = "spins", Amount = 1 } },
	{ Id = "t3",  Cost = 1600, Name = "x2 Boost (30 min)",  Icon = "⚡", Image = ICONS.boost2, Rarity = "rare",
		Reward = { Kind = "boost", Mult = 2, Duration = 30 * 60 } },
	{ Id = "t4",  Cost = 1950, Name = "10,000 Points",      Icon = "💎", Image = ICONS.points, Rarity = "rare",
		Reward = { Kind = "points", Amount = 10000 } },
	{ Id = "t5",  Cost = 2300, Name = "2 Free Spins",       Icon = "🎡", Image = ICONS.spins, Rarity = "epic",
		Reward = { Kind = "spins", Amount = 2 } },
	{ Id = "t6",  Cost = 2550, Name = "x5 Boost (30 min)",  Icon = "⚡", Image = ICONS.boost5, Rarity = "epic",
		Reward = { Kind = "boost", Mult = 5, Duration = 30 * 60 } },
	{ Id = "t7",  Cost = 2900, Name = "20,000 Points",      Icon = "💎", Image = ICONS.points, Rarity = "epic",
		Reward = { Kind = "points", Amount = 20000 } },
	{ Id = "t8",  Cost = 3200, Name = "4 Free Spins",       Icon = "🎡", Image = ICONS.spins, Rarity = "legendary",
		Reward = { Kind = "spins", Amount = 4 } },
	{ Id = "t9",  Cost = 3700, Name = "x10 Boost (1 hour)", Icon = "⚡", Image = ICONS.boost10, Rarity = "legendary",
		Reward = { Kind = "boost", Mult = 10, Duration = 60 * 60 } },
	-- 🎁 LE DERNIER PALIER : le Shockwave Hammer (limité, numéroté) — arrive avec son installeur.
	--    Tant que le Tool « ShockwaveHammer » n'est pas dans ServerStorage ▸ ChristmasEventTools :
	--    carte « COMING SOON », non achetable (vérifié par le serveur).
	{ Id = "t10", Cost = 6300, Name = "Shockwave Hammer", Icon = "🔨", Image = "", Rarity = "mythic",
		Reward = { Kind = "tool", Tool = "ShockwaveHammer" } },
}
-- Total : 26 450 coins (Halloween : 20 000). Un joueur qui fait ses dailies + hebdos + les zones presque
-- chaque jour finit en ~11-12 jours (l'event dure ~20 jours) ; un joueur plus tranquille arrive vers le palier 7.
