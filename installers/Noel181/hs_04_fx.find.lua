					if p ~= player then remote:FireClient(p, "FX", player, dir.Magnitude > 0.1 and dir.Unit or nil) end
