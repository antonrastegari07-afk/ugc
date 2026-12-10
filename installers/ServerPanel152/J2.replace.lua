			failureConn = failureRemote.OnClientEvent:Connect(function(reason)
				-- [ServerPanel152] le bouton qui attendait affiche POURQUOI (plein, attente, fermé…)
				local cur = JoinUI.current
				JoinUI.current = nil
				resetJoins()
				if cur and cur.btn.Parent then cur.fail(type(reason) == "string" and reason or "failed") end
				if isOpen then refresh(false) end
			end)
