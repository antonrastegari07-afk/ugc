		-- ⚡ [PerfFix v1] billboards du PlayerGui adornés à ta tête : parcours LÉGER (2 niveaux)
		--    au lieu de tout le PlayerGui (des milliers d'objets → petit à-coup au moment de viser).
		--    Tes billboards de tête (rang, points, VIP…) sont dans le perso : déjà couverts plus haut.
		if not quick then
			local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pg then
				for _, c in ipairs(pg:GetChildren()) do
					if c:IsA("BillboardGui") then consider(c)
					elseif c:IsA("Folder") then
						for _, d in ipairs(c:GetChildren()) do if d:IsA("BillboardGui") then consider(d) end end
					end
				end
			end
		end
