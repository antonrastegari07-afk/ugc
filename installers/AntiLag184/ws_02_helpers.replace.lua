	-- [AntiLag184] 🛡️ RELAIS PROPRES : ce que le client envoie pour les AUTRES joueurs (style de tracer,
	--   roquette) est recopié champ par champ, avec le bon type et des valeurs bornées. Avant, une table
	--   géante ou piégée envoyée par un tricheur était renvoyée telle quelle à tout le serveur (réseau
	--   saturé → tout le monde lag ou se fait déconnecter). Un joueur normal ne voit aucune différence.
	local AL_STYLE_NUM = { Transparency = { 0, 1 }, TailTransparency = { 0, 1 }, LightBrightness = { 0, 50 },
		LightRange = { 0, 100 }, Life = { 0, 10 }, TrailLength = { 0, 2000 }, Speed = { 0, 100000 },
		Width = { 0, 20 }, MaxTravelTime = { 0, 10 }, FarWidthBoost = { 0, 50 }, TailWidth = { 0, 20 } }
	local AL_STYLE_COL = { "Color", "LightColor", "CoreColor" }
	local AL_STYLE_BOOL = { "AdaptiveSpeed", "SingleBullet" }
	local AL_RK_NUM = { Speed = { 1, 2000 }, Gravity = { -500, 500 }, MaxLife = { 0, 15 }, Range = { 0, 5000 },
		ArmTime = { 0, 2 }, BSize = { 0, 20 }, BLB = { 0, 50 }, BLR = { 0, 100 }, ESize = { 0, 80 },
		EShake = { 0, 5 }, ERadius = { 0, 100 } }
	local AL_RK_COL = { "BC1", "BC2", "BLC", "EColor" }
	local AL_RK_STR = { "MissileModelName", "MissileName", "BoosterName", "ESound" }
	local function alNum(v, lo, hi)
		if type(v) ~= "number" or v ~= v then return nil end
		return math.clamp(v, lo, hi)
	end
	local function alStyle(s)
		if type(s) ~= "table" then return nil end
		local out = {}
		for k, r in pairs(AL_STYLE_NUM) do
			local v = alNum(s[k], r[1], r[2])
			if v then out[k] = v end
		end
		for _, k in ipairs(AL_STYLE_COL) do
			if typeof(s[k]) == "Color3" then out[k] = s[k] end
		end
		for _, k in ipairs(AL_STYLE_BOOL) do
			if type(s[k]) == "boolean" then out[k] = s[k] end
		end
		if type(s.Style) == "string" and #s.Style <= 16 then out.Style = s.Style end
		local sz = s.Size
		if typeof(sz) == "Vector3" then
			local x, y, z = alNum(sz.X, 0, 20), alNum(sz.Y, 0, 20), alNum(sz.Z, 0, 50)
			if x and y and z then out.Size = Vector3.new(x, y, z) end
		elseif type(sz) == "number" then
			out.Size = alNum(sz, 0, 20)
		end
		return out
	end
	local function alRocket(d)
		if type(d) ~= "table" then return nil end
		local out = {}
		for k, r in pairs(AL_RK_NUM) do
			local v = alNum(d[k], r[1], r[2])
			if v then out[k] = v end
		end
		for _, k in ipairs(AL_RK_COL) do
			if typeof(d[k]) == "Color3" then out[k] = d[k] end
		end
		for _, k in ipairs(AL_RK_STR) do
			if type(d[k]) == "string" and #d[k] <= 64 then out[k] = d[k] end
		end
		local o = d.Orient
		if typeof(o) == "CFrame" and o.Position.Magnitude < 1000 and o.LookVector.Magnitude > 0.5 then
			out.Orient = o
		end
		if not (out.MissileModelName and out.MissileName) then return nil end
		return out
	end
	-- le point de départ (canon) doit être près du tireur (sinon : effet ignoré, aucune sanction)
	local function alNearShooter(ch, pos, maxD)
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if not (root and root:IsA("BasePart")) then return false end
		return (root.Position - pos).Magnitude <= maxD
	end
	local function alSetAttr(inst, k, v)
		if inst:GetAttribute(k) ~= v then inst:SetAttribute(k, v) end
	end
	-- 🚀 roquettes tirées récemment par CETTE arme (pour les dégâts d'explosion, voir « Damage »)
	local alShots = {}

	Receiver.OnServerEvent:Connect(function(player, action, ...)
