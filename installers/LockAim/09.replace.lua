	local function RestoreShiftLock(deferRestore, preserveTouches)
		if Extra and Extra.lockAimReset then Extra.lockAimReset() end   -- 🎯 [LockAim v1] on sort du lock = fin de visée
