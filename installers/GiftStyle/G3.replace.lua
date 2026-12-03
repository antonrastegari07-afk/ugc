	l.TextColor3 = props.color or COLORS.TEXT_WHITE
	if SETTINGS_STYLE and SS.SUB_FONT and props.color
		and (props.color == COLORS.TEXT_GREY or props.color == COLORS.TEXT_DIM) then
		l.FontFace = SS_SUB_FONT  -- [GiftStyle v1] petit texte façon Settings
	end
