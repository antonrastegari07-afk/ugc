			owners[p.UserId] = false
			holds[p.UserId] = nil                         -- [Noel180]
			memory["owner_" .. p.UserId] = nil
			memory["hold_" .. p.UserId] = nil
