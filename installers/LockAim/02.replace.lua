		local busy = Extra.aimBusy()
		-- 🎯 [LockAim v1] intention de viser (la caméra lock décide à chaque image si c'est permis)
		Extra.lockAimWant = (held.mouse or held.key or held.mobile or held.pad) and true or false
