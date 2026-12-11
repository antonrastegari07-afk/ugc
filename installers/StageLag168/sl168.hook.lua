-- [StageLag168] réglages de la map (réversibles : l'ancienne valeur est gardée dans un attribut)
--   Niveau 96 : les 320 pics des 4 pièges ne sont plus pris par les rayons (caméra, armes…)
--               → CanQuery = false (ils ne touchent et ne bloquent déjà rien) ;
--               détail du mesh « Automatic » au lieu de « Precise » (moins de triangles de loin).
--   Niveau 124 / île de fin : 5 lumières à luminosité 0 (invisibles mais calculées) éteintes ;
--               neige « effectpart » : 50 → 25 particules/s (≈ 1100 → 550 flocons à l'écran) ;
--               lumières des plateformes mobiles éteintes (une lumière qui bouge = recalcul à chaque image).
local A = "StageLag168"
local function list()
	local out = {}
	for _, z in ipairs(workspace:GetChildren()) do
		if z.Name == "spiketrap" then
			for _, d in ipairs(z:GetDescendants()) do
				if d:IsA("MeshPart") and d.Name == "Spike" then table.insert(out, { kind = "spike", o = d }) end
			end
		elseif z.Name == "MovingPlatform" then
			for _, d in ipairs(z:GetDescendants()) do
				if d:IsA("PointLight") then table.insert(out, { kind = "mlight", o = d }) end
			end
		end
	end
	local endMap = workspace:FindFirstChild("Christmas map 2026 end")
	if endMap then
		for _, d in ipairs(endMap:GetDescendants()) do
			if d:IsA("PointLight") and (d.Brightness <= 0 or d:GetAttribute(A) ~= nil) then
				table.insert(out, { kind = "dlight", o = d })
			elseif d:IsA("ParticleEmitter") and d.Parent and d.Parent.Name == "effectpart" then
				table.insert(out, { kind = "snow", o = d })
			end
		end
	end
	return out
end
local H = {}
function H.prepare(reverse)
	local L = list()
	local done, todo = 0, 0
	for _, e in ipairs(L) do if e.o:GetAttribute(A) ~= nil then done += 1 else todo += 1 end end
	if reverse then return { installed = done > 0, lines = {} } end
	return { installed = todo == 0 and done > 0, lines = { "🗺️ map : " .. #L .. " réglages (pics, lumières, neige)" } }
end
function H.apply()
	local n = { spike = 0, mlight = 0, dlight = 0, snow = 0 }
	local rfOk = true
	for _, e in ipairs(list()) do
		local o = e.o
		if o:GetAttribute(A) == nil then
			if e.kind == "spike" then
				local rf = nil
				pcall(function() rf = o.RenderFidelity.Name end)
				o:SetAttribute(A, (o.CanQuery and "1" or "0") .. "|" .. tostring(rf or ""))
				o.CanQuery = false
				local ok = pcall(function() o.RenderFidelity = Enum.RenderFidelity.Automatic end)
				if not ok then rfOk = false end
			elseif e.kind == "snow" then
				o:SetAttribute(A, o.Rate)
				if o.Rate > 25 then o.Rate = 25 end
			else
				o:SetAttribute(A, o.Enabled)
				o.Enabled = false
			end
			n[e.kind] += 1
		end
	end
	local lines = {
		string.format("🔺 niveau 96 : %d pics allégés", n.spike),
		string.format("💡 niveau 124 : %d lumières invisibles éteintes, %d lumières de plateformes mobiles éteintes", n.dlight, n.mlight),
		string.format("❄️ neige de l'île de fin : %d émetteur(s) à 25 particules/s", n.snow),
	}
	if not rfOk then table.insert(lines, "ℹ️ détail des pics : Studio n'a pas permis de changer RenderFidelity (pas grave, le reste est fait)") end
	return lines
end
function H.revert()
	local n = 0
	for _, e in ipairs(list()) do
		local o, v = e.o, e.o:GetAttribute(A)
		if v ~= nil then
			if e.kind == "spike" then
				local q, rf = tostring(v):match("^(%d)|(.*)$")
				o.CanQuery = q ~= "0"
				if rf and rf ~= "" then pcall(function() o.RenderFidelity = Enum.RenderFidelity[rf] end) end
			elseif e.kind == "snow" then
				if type(v) == "number" then o.Rate = v end
			else
				o.Enabled = v == true
			end
			o:SetAttribute(A, nil)
			n += 1
		end
	end
	return { "↩️ map : " .. n .. " réglages remis comme avant" }
end
return H
