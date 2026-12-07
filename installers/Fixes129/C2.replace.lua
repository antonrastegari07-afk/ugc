-- [Fixes129] 📐 REPÈRE MESURÉ PAR ScreenGui : décalage ET échelle.
--   Le sprint et la glissade (MechanicsGui) sortaient plus gros et décalés (la glissade hors de l'écran) :
--   leur ScreenGui n'a pas le même repère que les autres. On MESURE une fois où le bouton s'affiche
--   vraiment (position + taille) et on en déduit le repère exact de son ScreenGui :
--      centre affiché = origine + échelle × Position   ·   taille affichée = échelle × Size
--   Puis on le replace. Pas de boucle : 3 essais max, refaits seulement si le ScreenGui se rallume.
local placeButton, placeAmmo
local tf = setmetatable({}, { __mode = "k" })        -- [parent] = { o = origine (Vector2), s = échelle }
local measuring, mTarget = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local function measure(obj, x, y, d, px, py, sd, again)
	mTarget[obj] = { Vector2.new(x, y), obj.Parent, d, Vector2.new(px, py), sd }
	if measuring[obj] then return end
	measuring[obj] = true
	RunService.Heartbeat:Once(function()
		measuring[obj] = nil
		local t = mTarget[obj]
		local parent = obj.Parent
		if not (t and parent and parent == t[2] and obj.Visible) then return end
		local sg = obj:FindFirstAncestorWhichIsA("LayerCollector")
		if not (sg and sg.Enabled) then return end
		local abs = obj.AbsoluteSize
		if abs.X < 2 then return end
		local at = obj.AbsolutePosition + abs * 0.5 - refGui.AbsolutePosition
		if (t[1] - at).Magnitude <= 1.5 and math.abs(abs.X - t[3]) <= 2 then return end
		if (tries[obj] or 0) >= 3 then return end
		tries[obj] = (tries[obj] or 0) + 1
		local s = abs.X / math.max(1, t[5])
		if math.abs(s - 1) < 0.02 then s = 1 end
		tf[parent] = { o = at - t[4] * s, s = s }
		again()
	end)
end
-- le ScreenGui se rallume (MechanicsGui est éteint tant qu'on n'a pas d'arme) → on revérifie sa place
local enHooked = setmetatable({}, { __mode = "k" })
local function watchEnabled(btn, id)
	if enHooked[btn] then return end
	local sg = btn:FindFirstAncestorWhichIsA("LayerCollector"); if not sg then return end
	enHooked[btn] = true
	sg:GetPropertyChangedSignal("Enabled"):Connect(function()
		if sg.Enabled and btn.Parent and managed[btn] then
			tries[btn] = 0
			task.defer(function()
				if btn.Parent then placeButton(btn, id) end
				if placeAmmo then placeAmmo() end
			end)
		end
	end)
end

function placeButton(btn, id)
	local e = layout[id]; if not (e and btn.Parent) then return end
	local k = K()
	local x, y = toScreen(e)
	local d = math.floor(e.size * k + 0.5)
	local m = tf[btn.Parent]
	local ox, oy, s
	if m then ox, oy, s = m.o.X, m.o.Y, m.s else ox, oy = originOf(btn.Parent); s = 1 end
	local sd = math.max(1, math.floor(d / s + 0.5))
	local px, py = math.floor((x - ox) / s + 0.5), math.floor((y - oy) / s + 0.5)
	applying[btn] = true
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.Size = UDim2.fromOffset(sd, sd)
	btn.Position = UDim2.fromOffset(px, py)
	applying[btn] = nil
	measure(btn, x, y, d, px, py, sd, function() placeButton(btn, id) end)
	watchEnabled(btn, id)
end
