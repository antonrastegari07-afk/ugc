for i, ps in PASS do
	badges[ps.badge] = makeBadge(i + 1, BADGE_ICON[ps.badge], ps.label, C.Accent)
end
-- ⏳ [SubPopup v6] abonnement x5 / x10 EN COURS (30 jours) : badge vert « SUB x5 » / « SUB x10 »
--    (caché s'il a déjà le pass permanent du même niveau : le badge x5 / x10 suffit)
local SUB_COLOR = Color3.fromRGB(80, 225, 120)
badges.sub5 = makeBadge(#PASS + 2, BADGE_ICON.boost5, "SUB x5", SUB_COLOR)
badges.sub10 = makeBadge(#PASS + 3, BADGE_ICON.boost10, "SUB x10", SUB_COLOR)
