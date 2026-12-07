				default = false },
		},
	},
}

-- [Fixes132] ordre des onglets : AUDIO et DISPLAY passent avant COMBAT (le reste garde son ordre)
do
	local first = { "audio", "display" }
	for i = #first, 1, -1 do
		for j, cat in ipairs(C.Categories) do
			if cat.id == first[i] then
				table.insert(C.Categories, 1, table.remove(C.Categories, j))
				break
			end
		end
	end
end

-- Boutons du bas