local RELOAD_BLOCKED_ATTRS = { "Ziplining", "AdminFly", "Ragdolled", "Ragdoll", "IsRagdoll", "JustRebirthed" }

-- [ReloadSafe152] 🛬 VÉRIFICATION DE L'ENDROIT DU RETOUR D'AFK
--   Avant : la position était prise au premier sol trouvé jusqu'à 40 studs SOUS le joueur (même s'il sautait),
--   sans vérifier qu'il y avait la place pour le corps, et le client ne tenait le perso que 0,5 s, même si
--   le SOL n'était pas encore chargé chez lui (une simple déco autour suffisait) → le perso tombait à travers,
--   puis le sol apparaissait autour de lui : coincé dans la map, il se débattait et l'anti-triche le punissait.
--   Maintenant : position gardée seulement si le joueur est POSÉ sur un sol fixe avec la place pour le corps ;
--   revérifiée sur le nouveau serveur ; zone chargée chez le client AVANT le téléport ; sinon → son checkpoint.
local ReloadSafe = {}
function ReloadSafe.params()
	local ignore = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then table.insert(ignore, p.Character) end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	return params
end
-- hauteur du HRP au-dessus des pieds (R15 : HipHeight + ½ HRP, R6 : 2 + ½ HRP)
function ReloadSafe.stand(hum, hrp)
	if hum and hrp and hum.RigType == Enum.HumanoidRigType.R15 then return hum.HipHeight + hrp.Size.Y / 2 end
	return 2 + ((hrp and hrp.Size.Y) or 2) / 2
end
-- Sol fixe juste sous ces pieds (± 1,5 stud) ET corps libre (rien dans les 5 studs au-dessus) → hauteur du sol
function ReloadSafe.floorAt(feet, params)
	local down = workspace:Raycast(feet + Vector3.new(0, 1.5, 0), Vector3.new(0, -3.5, 0), params)
	if not down or not down.Instance or down.Normal.Y < RELOAD_GROUND_MIN_NORMAL_Y then return nil end
	local okG, grounded = pcall(function() return down.Instance:IsGrounded() end)
	if not okG or not grounded then return nil end
	local floorY = down.Position.Y
	local base = Vector3.new(feet.X, floorY + 0.4, feet.Z)
	-- vers le haut depuis les pieds (centre + 4 côtés) : un plafond trop bas / une part = pas la place
	for _, off in ipairs({ Vector3.zero, Vector3.new(0.8, 0, 0), Vector3.new(-0.8, 0, 0),
		Vector3.new(0, 0, 0.6), Vector3.new(0, 0, -0.6) }) do
		if workspace:Raycast(base + off, Vector3.new(0, 5.2, 0), params) then return nil end
	end
	-- vers le bas depuis au-dessus de la tête : détecte une part dans laquelle les pieds seraient DÉJÀ enfoncés
	if workspace:Raycast(base + Vector3.new(0, 5.6, 0), Vector3.new(0, -5.4, 0), params) then return nil end
	return floorY
end
