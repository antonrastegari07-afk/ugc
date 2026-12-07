	local charHiddenLocal = false
	-- [Fixes138] 👤 1re PERSONNE : on voyait l'INTÉRIEUR de la tête et des accessoires au respawn.
	--   Avant, le perso était caché UNE seule fois, puis plus jamais revérifié. Or au respawn la tête et
	--   les accessoires arrivent APRÈS (chargement de l'apparence), et la caméra de Roblox peut remettre
	--   la transparence à 0 → ils restaient visibles dans la caméra.
	--   Maintenant, en 1re personne : liste des pièces du perso gardée à jour (DescendantAdded) et
	--   chaque image on recache seulement ce qui a été réaffiché (simple lecture sinon, pas de GetDescendants).
	--   L'arme (Tool) n'est pas dans la liste : elle garde sa propre règle (SetRealLocalHidden).
	local hideList, hideListChar, hideConn = {}, nil, nil
	local function hideable(d)
		return ((d:IsA("BasePart") and d.Name ~= "HumanoidRootPart") or d:IsA("Decal"))
			and d:FindFirstAncestorWhichIsA("Tool") == nil
	end
	SetWholeCharacterHidden = function(hidden)
		if hidden and MyCharacter then
			if hideListChar ~= MyCharacter then
				hideListChar = MyCharacter
				table.clear(hideList)
				if hideConn then hideConn:Disconnect() end
				for _, d in ipairs(MyCharacter:GetDescendants()) do
					if hideable(d) then table.insert(hideList, d) end
				end
				hideConn = MyCharacter.DescendantAdded:Connect(function(d)
					if hideable(d) then table.insert(hideList, d) end
				end)
			end
			local n, i = #hideList, 1
			while i <= n do
				local d = hideList[i]
				if d.Parent == nil then
					hideList[i] = hideList[n]; hideList[n] = nil; n -= 1   -- pièce retirée
				else
					if d.LocalTransparencyModifier ~= 1 then d.LocalTransparencyModifier = 1 end
					i += 1
				end
			end
		end
		if charHiddenLocal == hidden and hidden then return end
		charHiddenLocal = hidden
		if not MyCharacter then return end
		local t = hidden and 1 or 0
