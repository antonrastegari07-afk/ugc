-- [Fixes128] zone SÛRE de l'écran (sans les bords arrondis / l'encoche) : avant, les boutons allaient
--   jusqu'au bord physique et Roblox les coupait (ClipToDeviceSafeArea)
pcall(function() refGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)