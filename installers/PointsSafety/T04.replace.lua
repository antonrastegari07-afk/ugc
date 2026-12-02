		warn("⚠️ Save échoué " .. userId .. " (tentative " .. (retryCount + 1) .. "): " .. tostring(err))
		task.wait(1 + retryCount * 2)   -- 🛡️ [PtsSafe v1] 1 s, 3 s, 5 s : laisse le budget DataStore se reconstituer
