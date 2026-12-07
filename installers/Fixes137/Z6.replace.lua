function M.RequestCancelSprint() cancelSprintBindable:Fire() end

-- [Fixes137] le bouton SAUT PvP (mobile) prévient la mécanique : un saut annule le slide
local jumpPressedBindable = Instance.new("BindableEvent")
M.JumpPressed = jumpPressedBindable.Event
function M.NotifyJump() jumpPressedBindable:Fire() end
