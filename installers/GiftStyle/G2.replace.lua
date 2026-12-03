	s.Transparency = transparency or 0
	if SETTINGS_STYLE and SS.SOFT_BORDERS
		and (s.Color == COLORS.BORDER_SUBTLE or s.Color == COLORS.BORDER_BRIGHT) then
		s.Transparency = math.max(s.Transparency, 0.4)  -- [GiftStyle v1] contour discret
	end
