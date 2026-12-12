	while allowed(uid) and player.Parent and not settledOk(uid) and os.clock() - tw < 90 do task.wait(0.5) end   -- [Noel180] Halloween ne charge plus les joueurs : plus d'attente de 90 s
