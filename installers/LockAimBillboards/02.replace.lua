		Extra.lockAimAlpha = a
		-- 🪧 [LockAimBB v1] un billboard recréé pendant la visée est caché lui aussi (1 vérif / s)
		if Extra.lockAimOn and Extra.lockAimBillboards and os.clock() - (Extra.lockAimBBAt or 0) > 1 then
			Extra.lockAimBillboards(true, true)
		end
		return a
