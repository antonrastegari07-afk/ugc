-- [AdminPvP157] F = fly ON / OFF. F rallume le fly seulement si tu l'as déjà allumé une fois depuis le
--   panel pendant cette partie (F sert aussi au jetpack / à la cachette : pas de fly par accident)
--   (état rangé dans `economy` : ce fichier est à la limite des 200 variables locales)
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode ~= Enum.KeyCode.F then return end
	if flying then stopFly() elseif economy.flyArmed then startFly() end
end)