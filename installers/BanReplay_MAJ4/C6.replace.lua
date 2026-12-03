			if not watching then return end
			--  [BanReplay v4] une caméra du jeu peut repasser en Custom : on la reprend
			--  à chaque image (même méthode que le spectate admin)
			if cam.CameraType ~= Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Scriptable end
			if playing then
