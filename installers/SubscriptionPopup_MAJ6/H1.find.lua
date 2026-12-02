for i, ps in PASS do
	badges[ps.badge] = makeBadge(i + 1, BADGE_ICON[ps.badge], ps.label, C.Accent)
end
