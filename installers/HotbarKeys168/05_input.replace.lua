
-- [HotbarKeys168] clavier ↔ manette ↔ doigt : chiffres et LB / RB suivent l'appareil utilisé (événement)
UserInputService.LastInputTypeChanged:Connect(function() HK.update() end)

buildUI()
watchContainers()