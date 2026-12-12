-- [Noel179] étape spéciale : refait ReplicatedStorage ▸ ShockwaveHammerPreview (le marteau de l'aperçu du pass
-- et de l'icône de la quête) à partir des VRAIS marteaux, en copiant chaque outil EN ENTIER :
-- le médaillon numéroté reste accroché (Motor_Medal + soudures des plaques) et les textures PBR sont gardées.
-- L'ancienne copie (v178, sans médaillon) est rangée dans ServerStorage ▸ _Noel179_OldPreview et revient à la désinstallation.
local H = {}
local ID = "Noel179"
local SS = game:GetService("ServerStorage")
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local OLD = "_Noel179_OldPreview"

local function tools()
	local f = SS:FindFirstChild("ShockwaveHammer")
	return f and f:FindFirstChild("Hammer_Normal"), f and f:FindFirstChild("Hammer_Gold")
end

function H.precheck(reverse)
	if reverse then return nil end
	local fx = RS:FindFirstChild("HammerFX")
	if not (fx and fx:GetAttribute("InstalledBy") == "Noel178" and SSS:FindFirstChild("ShockwaveHammer_Server")) then
		return "la v178 n'est pas installée : installe d'abord INSTALLERS_v178 (Noel178), puis relance Noel179"
	end
	return nil
end

function H.prepare(reverse)
	local pv = RS:FindFirstChild("ShockwaveHammerPreview")
	local mine = pv ~= nil and pv:GetAttribute("FixedBy") == ID
	if reverse then
		return { installed = mine, lines = mine and { "👀 aperçu du marteau : remet la copie de la v178" } or {} }
	end
	local tN, tG = tools()
	local lines = {}
	if tN and tG then
		table.insert(lines, "👀 ReplicatedStorage ▸ ShockwaveHammerPreview refait depuis les vrais marteaux (médaillon + PBR)")
	else
		table.insert(lines, "⚠️ ServerStorage ▸ ShockwaveHammer ▸ Hammer_Normal / Hammer_Gold introuvables : aperçu laissé tel quel")
	end
	return { installed = mine, lines = lines }
end

function H.apply()
	local out = {}
	local tN, tG = tools()
	if not (tN and tG) then
		table.insert(out, "⚠️ marteaux introuvables dans ServerStorage ▸ ShockwaveHammer : aperçu non refait")
		return out
	end
	local cur = RS:FindFirstChild("ShockwaveHammerPreview")
	if cur and cur:GetAttribute("FixedBy") == ID then
		cur:Destroy()   -- réinstallation : on refait la copie
	elseif cur then
		local o = SS:FindFirstChild(OLD)
		if o then o:Destroy() end
		cur.Name = OLD
		cur.Parent = SS
	end
	local pf = Instance.new("Folder")
	pf.Name = "ShockwaveHammerPreview"
	pf:SetAttribute("InstalledBy", "Noel178")
	pf:SetAttribute("FixedBy", ID)
	for _, t in ipairs({ tN, tG }) do
		local c = t:Clone()   -- l'outil entier : les liens Motor_Medal / soudures restent entre les copies
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then d:Destroy() end
		end
		local mdl = Instance.new("Model")
		mdl.Name = t:GetAttribute("Gold") and "Gold" or "Normal"
		for _, ch in ipairs(c:GetChildren()) do ch.Parent = mdl end
		for k, v in pairs(t:GetAttributes()) do mdl:SetAttribute(k, v) end
		mdl:SetAttribute("InstalledBy", nil)
		mdl.PrimaryPart = mdl:FindFirstChild("Handle")
		c:Destroy()
		mdl.Parent = pf
		local med = mdl:FindFirstChild("Medal")
		table.insert(out, "👀 aperçu " .. mdl.Name .. (med and " : avec le médaillon numéroté" or " : (pas de médaillon dans l'outil)"))
	end
	pf.Parent = RS
	return out
end

function H.revert()
	local out = {}
	local pv = RS:FindFirstChild("ShockwaveHammerPreview")
	if pv and pv:GetAttribute("FixedBy") == ID then pv:Destroy() end
	local o = SS:FindFirstChild(OLD)
	if o then
		o.Name = "ShockwaveHammerPreview"
		o.Parent = RS
		table.insert(out, "👀 aperçu du marteau de la v178 remis")
	end
	return out
end

return H
