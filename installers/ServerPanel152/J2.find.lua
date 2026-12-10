			failureConn = failureRemote.OnClientEvent:Connect(function()
				resetJoins()
				if isOpen then refresh(false) end
			end)
