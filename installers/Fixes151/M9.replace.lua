				-- [Fixes151] lunette absente OU effacée par un autre script → recréée (avant : plus jamais)
				if ScopeAlpha > 0.001 and (not ScopeGui or not ScopeGui.Parent) then CreateScope() end
