			-- 🛡️ [DSGuard v1] réserve portée de 6 à 40 ; et si le budget reste bas, on n'y touche pas
			while getBudget() < 40 and os.clock() - guardT < 8 do task.wait(0.25) end
			if getBudget() < 40 then pending = pending - 1 ; continue end
