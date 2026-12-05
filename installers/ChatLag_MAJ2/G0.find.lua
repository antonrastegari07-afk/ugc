	local baseDimension = math.min(screenSize.X, screenSize.Y)
	return math.clamp(baseDimension / cfg.referenceSize, cfg.minScale, cfg.maxScale)
end
