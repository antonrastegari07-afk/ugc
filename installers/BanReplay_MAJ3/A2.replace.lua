			local src = r and r.name and playerGui:WaitForChild(r.name, 10)
			if not src and watching then   -- [BanReplay v3] 2e essai (avatar lent à charger)
				task.wait(3.2)
				local r2 = watching and call("rig", D.uid)
				src = r2 and r2.name and playerGui:WaitForChild(r2.name, 10)
			end
			if not src or not watching then
				if watching then toast("⚠️ Avatar indisponible : silhouette rouge à la place", false) end
				return
			end
			--  [BanReplay v3] avant : si l'avatar n'était pas « Archivable », :Clone()
			--  rendait nil → silhouette rouge pour toujours. On force la copie.
			pcall(function()
				src.Archivable = true
				for _, d in ipairs(src:GetDescendants()) do d.Archivable = true end
			end)
			local ok, clone = pcall(function() return src:Clone() end)
			if not ok or not clone then ok, clone = true, src end   -- dernier recours : l'original
