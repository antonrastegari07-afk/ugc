					--  [BanReplay v4] l'avatar arrive dans ReplicatedStorage ▸ BanReplayRigs
					local rigs = ReplicatedStorage:WaitForChild("BanReplayRigs", 15)
					src = (rigs and rigs:WaitForChild(r.name, 15)) or playerGui:FindFirstChild(r.name)
