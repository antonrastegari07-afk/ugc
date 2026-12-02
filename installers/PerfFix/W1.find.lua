		-- billboards créés côté client (dans le PlayerGui, Adornee = ta tête) : seulement au début
		if not quick then
			scan(Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
		end
