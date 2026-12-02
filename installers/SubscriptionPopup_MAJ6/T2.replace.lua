			old.tx[pid] = now
			-- 🧾 [SubPopup v6] historique des paiements (date, Robux payés, jours) pour « MY SUBSCRIPTION »
			old.h = type(old.h) == "table" and old.h or {}
			table.insert(old.h, { t = now, m = mult, r = tonumber(receiptInfo.CurrencySpent) or 0, d = days })
			while #old.h > 15 do table.remove(old.h, 1) end
			-- 🛡️ bonus de plafond anti-triche À APPLIQUER
