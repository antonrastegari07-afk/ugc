local alFlushQueued = false   -- [AntiLag184] un envoi groupé est déjà prévu
castEvent.OnServerEvent:Connect(function(plr, key)
