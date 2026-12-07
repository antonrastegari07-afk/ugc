local _claimedTouches = setmetatable({}, { __mode = "k" })

-- [Fixes136] 👆 DOIGT « FRAIS » : un bouton ne réagit qu'à un doigt POSÉ dessus.
--   Avant : on tournait la caméra en glissant le doigt, on passait sur le bouton de tir → ça tirait.
--   On note où et quand chaque doigt se pose ; un doigt qui arrive en glissant (posé il y a plus
--   de 0,25 s, ou déjà bougé de plus de 28 px) est refusé par TOUS les boutons. 0 boucle.
local _touchBorn = setmetatable({}, { __mode = "k" })   -- [doigt] = { heure, position de départ }
pcall(function()
	UserInputService.TouchStarted:Connect(function(t)
		_touchBorn[t] = { os.clock(), Vector2.new(t.Position.X, t.Position.Y) }
	end)
	UserInputService.TouchEnded:Connect(function(t) _touchBorn[t] = nil end)
end)
function M.IsFreshTouch(input)
	if not input or input.UserInputType ~= Enum.UserInputType.Touch then return true end
	local b = _touchBorn[input]
	if not b then return true end   -- pas encore noté (même image) : c'est un vrai appui
	if os.clock() - b[1] > 0.25 then return false end
	return (Vector2.new(input.Position.X, input.Position.Y) - b[2]).Magnitude <= 28
end

function M.ClaimTouch(input)
	if not input then return false end
	if _claimedTouches[input] then return false end
	if not M.IsFreshTouch(input) then return false end   -- [Fixes136] doigt qui glisse dessus : ignoré
