-- [AdminPvP157] 💬 Fenêtre « PvP RESTRICTED / BANNED » (créée par PvPRestrict152) : on y ajoute, comme dans
--   la fenêtre UGC restreinte, comment faire appel : « si tu penses que c'est une erreur, envoie-nous un DM
--   avec des preuves (une courte vidéo de ta partie est le mieux). Chaque appel est vérifié à la main. »
--   Ce script ne change NI la décision NI le serveur : seulement le texte affiché et la taille de la fenêtre.
local Players = game:GetService("Players")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local OLD = "If you think this is a mistake, please contact our support team."
local APPEAL = "If you believe this is a mistake, please DM us and include evidence — "
	.. "a short video of your gameplay is best. We review every appeal by hand."

local function fixBody(body)
	if body:GetAttribute("AppealBusy") then return end
	local t = body.Text
	if t == "" or string.find(t, "evidence", 1, true) then return end
	local s, e = string.find(t, OLD, 1, true)
	local new = s and (t:sub(1, s - 1) .. APPEAL .. t:sub(e + 1)) or (t .. "\n\n" .. APPEAL)
	body:SetAttribute("AppealBusy", true)
	body.Text = new
	body:SetAttribute("AppealBusy", nil)
end

local function hook(gui)
	if gui.Name ~= "PvPRestrictNotification" or gui:GetAttribute("Appeal157") then return end
	local panel = gui:WaitForChild("Panel", 5)
	local body = panel and panel:WaitForChild("Body", 5)
	if not (panel and body and body:IsA("TextLabel")) then return end
	gui:SetAttribute("Appeal157", true)
	-- un peu plus grande pour le texte en plus ; le texte s'adapte à la place (16 max, comme avant)
	panel.Size = UDim2.fromOffset(460, 320)
	local cons = panel:FindFirstChildOfClass("UISizeConstraint")
	if cons then cons.MaxSize = Vector2.new(460, 320) end
	body.TextScaled = true
	local tc = Instance.new("UITextSizeConstraint")
	tc.MaxTextSize = 16
	tc.MinTextSize = 9
	tc.Parent = body
	body:GetPropertyChangedSignal("Text"):Connect(function() fixBody(body) end)
	fixBody(body)
end

playerGui.ChildAdded:Connect(function(c) task.spawn(hook, c) end)
for _, c in ipairs(playerGui:GetChildren()) do task.spawn(hook, c) end
