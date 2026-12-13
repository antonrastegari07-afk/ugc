	local fc = Instance.new("UITextSizeConstraint", footer)
	fc.MaxTextSize = 22; fc.MinTextSize = 10

	return { content = content, scroll = scroll, msg = msg, footer = footer }
