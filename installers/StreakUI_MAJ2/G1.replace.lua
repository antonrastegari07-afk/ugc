				if c:IsA("Tool") and c.Name == name and c:GetAttribute("AdminLoanId") == nil
					and c:GetAttribute("AAEventTool") == nil
					and c:GetAttribute("StreakPerm") == nil then   -- [StreakUI v2] les objets de streak restent
