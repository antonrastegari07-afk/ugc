	-- [Fixes136] le look, seulement s'il a changé (court : le réglage est limité à 300 caractères)
	local L = skin
	if L.alpha ~= LOOK_DEF.alpha or L.outline ~= LOOK_DEF.outline or L.press ~= LOOK_DEF.press
		or L.active ~= LOOK_DEF.active or L.icon ~= LOOK_DEF.icon then
		table.insert(parts, string.format("look=%d,%d,%d", L.alpha, L.outline, L.press * 100 + L.active * 10 + L.icon))
	end
	if #parts == 1 then return "default" end
	return table.concat(parts, ";")
