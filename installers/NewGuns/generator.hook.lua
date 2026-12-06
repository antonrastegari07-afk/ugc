-- 🔫 [NewGuns v1] FABRICATION DES ARMES + REGEN COIL
-- Lit les modèles de Workspace ▸ « new guns and regen coil. » ▸ Model (rien n'y est modifié)
-- et fabrique un vrai Tool par arme dans ServerStorage ▸ NewGuns, sur le modèle de ton AK47
-- (Handle, Flash, Receiver, WeaponHud, Recoil) : chaque pièce est remise droite, mise à
-- l'échelle de tes armes, soudée au Handle ; la main, le canon et le repère de visée sont
-- calculés depuis la forme de l'arme. Chaque arme reçoit 4 petits scripts :
--   Stats (ses chiffres), GunClient, GunServer, GunWeld (qui appellent GunTypes).
-- Le Regen Coil est copié dans ServerStorage ▸ RegenCoil avec un nouveau script serveur
-- (l'ancien script est DÉSACTIVÉ, pas supprimé).
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local ID = "NewGuns"

-- 📋 LES 129 ARMES : N = nom du Tool, Src = nom du modèle source, T = type, F/U = avant/dessus du modèle source
local ROWS = {
	{ N = "Beretta 92fs", Src = "Beretta 92fs", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 34, FireRate = 1/5, ClipSize = 15, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "Beretta M1951", Src = "Beretta M1951", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 38, FireRate = 1/5, ClipSize = 8, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "Desert Eagle", Src = "Deagle", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 48, FireRate = 1/3, ClipSize = 7, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "FNX-45", Src = "FNX-45", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 37, FireRate = 1/5, ClipSize = 15, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "Five-seven", Src = "Five-seven", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 30, FireRate = 1/6, ClipSize = 20, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "Glock 17", Src = "Glock 17", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 32, FireRate = 1/6, ClipSize = 17, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "M1911", Src = "M1911", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 40, FireRate = 1/5, ClipSize = 7, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "MP443", Src = "MP443", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 34, FireRate = 1/5, ClipSize = 17, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "PB", Src = "PB", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 30, FireRate = 1/5, ClipSize = 8, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "PM Makarov", Src = "PM Makarov", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 30, FireRate = 1/5, ClipSize = 8, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "USP", Src = "USP", Mesh = nil, T = "PISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 36, FireRate = 1/5, ClipSize = 12, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 1.7 } },
	{ N = "Stechkin APS", Src = "Stechkin APS", Mesh = nil, T = "MPISTOL", Sight = "Iron", Fire = "PISTOL", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 15, FireRate = 1/12, ClipSize = 20, SpareAmmo = 600, Headshot = 1.7, Pellets = 1, Reload = 1.8 } },
	{ N = "Chiappa Rhino", Src = "Chiappa Rhino", Mesh = nil, T = "REVOLVER", Sight = "Iron", Fire = "REV", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 0.4, ClipSize = 6, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 2.3 } },
	{ N = "Manurhin Mr93", Src = "Manurhin Mr93", Mesh = nil, T = "REVOLVER", Sight = "Iron", Fire = "REV", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 0.4, ClipSize = 6, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 2.3 } },
	{ N = "Mateba 2006m", Src = "Mateba 2006m", Mesh = nil, T = "REVOLVER", Sight = "Iron", Fire = "REV", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 64, FireRate = 0.4, ClipSize = 6, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 2.3 } },
	{ N = "S&W 29", Src = "S&W 29", Mesh = nil, T = "REVOLVER", Sight = "Iron", Fire = "REV", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 68, FireRate = 0.45, ClipSize = 6, SpareAmmo = 600, Headshot = 1.8, Pellets = 1, Reload = 2.3 } },
	{ N = "Taurus Raging Judge", Src = "Taurus Raging Judge", Mesh = nil, T = "REVOLVER", Sight = "Iron", Fire = "REV", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 14, FireRate = 1/2, ClipSize = 5, SpareAmmo = 600, Headshot = 1.8, Pellets = 6, Reload = 2.3 } },
	{ N = "Colt 9mm", Src = "Colt 9mm", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 16, FireRate = 1/12, ClipSize = 32, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "Danuvia 43M", Src = "Danuvia 43M", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 17, FireRate = 1/11, ClipSize = 40, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "FN P-90", Src = "FN P-90", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 14, FireRate = 1/15, ClipSize = 50, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "IMI UZI", Src = "IMI UZI", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 17, FireRate = 1/10, ClipSize = 32, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "Kriss Vector", Src = "Kriss Vector", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {1,0,0}, U = {0,0,1}, Bp = false, S = { Damage = 14, FireRate = 1/18, ClipSize = 25, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "MP5", Src = "MP5", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 16, FireRate = 1/13, ClipSize = 30, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "MP5SD", Src = "MP5SD", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 15, FireRate = 1/13, ClipSize = 30, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "MP7", Src = "MP7", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 14, FireRate = 1/15, ClipSize = 40, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "MP9", Src = "MP9", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 14, FireRate = 1/16, ClipSize = 30, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "Sig MPX", Src = "Sig MPX", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 15, FireRate = 1/14, ClipSize = 30, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "vz 26", Src = "vz 26", Mesh = nil, T = "SMG", Sight = "Iron", Fire = "SMG", F = {1,0,0}, U = {0,0,1}, Bp = false, S = { Damage = 17, FireRate = 1/11, ClipSize = 32, SpareAmmo = 510, Headshot = 1.7, Pellets = 1, Reload = 2.2 } },
	{ N = "A-545", Src = "A-545", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "A91", Src = "A91", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AAI ACR", Src = "AAI ACR", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AEK 971", Src = "AEK 971", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AEK-918G", Src = "AEK-918G", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AG-043", Src = "AG-043", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AKM", Src = "AKM", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 28, FireRate = 1/9, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AKS-74U", Src = "AKS-74U", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 24, FireRate = 1/12, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AMB-17", Src = "AMB-17", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AMD-65", Src = "AMD-65", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 28, FireRate = 1/9, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "APS", Src = "APS", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AR-18", Src = "AR-18", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AS VAL", Src = "AS VAL", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 25, FireRate = 1/13, ClipSize = 20, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "AUG A-3", Src = "AUG A-3", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 26, FireRate = 1/11, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Ak-109", Src = "Ak-109", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Ak-47", Src = "Ak-47", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 28, FireRate = 1/9, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Ak-74", Src = "Ak-74", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Beretta ARX-160", Src = "Beretta ARX-160", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "C7A2", Src = "C7A2", Mesh = nil, T = "AR", Sight = "X3", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/12, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "CZ 805 Bren", Src = "CZ 805 Bren", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Colt ACR", Src = "Colt ACR", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "DT MDR-C", Src = "DT MDR-C", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "FAMAS", Src = "FAMAS", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 24, FireRate = 1/15, ClipSize = 25, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "FB Beryl", Src = "FB Beryl", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "G36", Src = "G36", Mesh = nil, T = "AR", Sight = "X3", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/12, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "HK XM8", Src = "HK XM8", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "HK33", Src = "HK33", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "HK416", Src = "HK416", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Honeybadger", Src = "Honeybadger", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 25, FireRate = 1/13, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Howa Type-89", Src = "Howa Type-89", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "IMI Galil", Src = "IMI Galil", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 27, FireRate = 1/10, ClipSize = 35, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "IWI ACE", Src = "IWI ACE", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Kalashnikov SR-1", Src = "Kalashnikov SR-1", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "L85A2", Src = "L85A2", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "M16A1", Src = "M16A1", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "M4A4", Src = "M4A4", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Mk47 mutant", Src = "Mk47 mutant", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 29, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Strix AR", Src = "Model", Mesh = "rbxassetid://9132817089", T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "OTs Groza", Src = "OTs Groza", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 27, FireRate = 1/10, ClipSize = 20, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Perun X16", Src = "Perun X16", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "STG-44", Src = "STG-44", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 29, FireRate = 1/8, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Scar L", Src = "Scar L", Mesh = nil, T = "AR", Sight = "Iron", Fire = "WEST", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "TKB-0146", Src = "TKB-0146", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "TKB-408", Src = "TKB-408", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 26, FireRate = 1/10, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Type-86", Src = "Type-86", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 26, FireRate = 1/11, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "Vz.58", Src = "Vz.58", Mesh = nil, T = "AR", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 28, FireRate = 1/12, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4 } },
	{ N = "An-94", Src = "An-94", Mesh = nil, T = "BURST", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 30, FireRate = 1/18, ClipSize = 30, SpareAmmo = 510, Headshot = 2.0, Pellets = 1, Reload = 2.4, BurstCount = 2, BurstDelay = 0.3 } },
	{ N = "ASH 12.7", Src = "ASH 12.7", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 40, FireRate = 1/6, ClipSize = 10, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "Ak-308", Src = "Ak-308", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "AK", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 34, FireRate = 1/7, ClipSize = 20, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "B&T APC-308", Src = "B&T APC-308", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "RIFLE", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 34, FireRate = 1/7, ClipSize = 20, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "Beretta ARX-200", Src = "Beretta ARX-200", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "RIFLE", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 34, FireRate = 1/7, ClipSize = 20, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "FN FAL", Src = "FN FAL", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "RIFLE", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 35, FireRate = 1/7, ClipSize = 20, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "HCAR", Src = "HCAR", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "RIFLE", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 34, FireRate = 1/8, ClipSize = 20, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "HK G3", Src = "HK G3", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "RIFLE", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 35, FireRate = 1/9, ClipSize = 20, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "Zastava M17", Src = "Zastava M17", Mesh = nil, T = "BATTLE", Sight = "Iron", Fire = "RIFLE", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 34, FireRate = 1/7, ClipSize = 20, SpareAmmo = 400, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "Dragunov MA", Src = "Dragunov MA", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 1/3, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "FD338", Src = "FD338", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 74, FireRate = 1/3, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "HK417", Src = "HK417", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 1/3, ClipSize = 20, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "M14 EBR", Src = "M14 EBR", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 58, FireRate = 1/3, ClipSize = 20, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "PSG-1", Src = "PSG-1", Mesh = nil, T = "DMR", Sight = "Sniper", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 70, FireRate = 0.2857, ClipSize = 5, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "SL-9", Src = "SL-9", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 1/3, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "SR-25", Src = "SR-25", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 1/3, ClipSize = 20, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "SVD", Src = "SVD", Mesh = nil, T = "DMR", Sight = "Sniper", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 65, FireRate = 1/3, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "SVDK", Src = "SVDK", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 72, FireRate = 1/3, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "SVDM", Src = "SVDM", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 1/3, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "SVDS", Src = "SVDS", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 60, FireRate = 1/3, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "SVU", Src = "SVU", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 58, FireRate = 1/4, ClipSize = 10, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "VSK 94", Src = "VSK 94", Mesh = nil, T = "DMR", Sight = "Iron", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 48, FireRate = 1/5, ClipSize = 20, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "VSS Vintorez", Src = "VSS Vintorez", Mesh = nil, T = "DMR", Sight = "Sniper", Fire = "SEMI", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 45, FireRate = 1/5, ClipSize = 20, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "Wa 2000", Src = "Wa 2000", Mesh = nil, T = "DMR", Sight = "Sniper", Fire = "SEMI", F = {1,0,0}, U = {0,0,-1}, Bp = true, S = { Damage = 72, FireRate = 1/3, ClipSize = 6, SpareAmmo = 300, Headshot = 2.0, Pellets = 1, Reload = 2.6 } },
	{ N = "Accuracy International AX50", Src = "Acuuracy International AX50", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 140, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Anzio 20mm", Src = "Anzio 20mm", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 160, FireRate = 1.5, ClipSize = 3, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 3.4, Range = 2000 } },
	{ N = "Barrett M99", Src = "Barrett M99", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 145, FireRate = 0.9, ClipSize = 1, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.0, Range = 2000 } },
	{ N = "Bushmaster Ba-50", Src = "Bushmaster Ba-50", Mesh = nil, T = "SNIPER", Sight = "X3", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 135, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "DSR-1", Src = "DSR-1", Mesh = nil, T = "SNIPER", Sight = "Iron", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = true, S = { Damage = 120, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "L118a1", Src = "L118a1", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 125, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "M200", Src = "M200", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {1,0,0}, U = {0,0,-1}, Bp = false, S = { Damage = 125, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "M24A2", Src = "M24A2", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 115, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "McMillan CS5", Src = "McMillan CS5", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 125, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "PGM Hecate II", Src = "PGM Hecate II", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 140, FireRate = 1.1, ClipSize = 7, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Sako TRG-42", Src = "Sako TRG-42", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 125, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Savage Arms Axis II", Src = "Savage Arms Axis II", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 110, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Serbu BFG 50", Src = "Serbu BFG 50", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 145, FireRate = 0.9, ClipSize = 1, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.0, Range = 2000 } },
	{ N = "Snipex Alligator", Src = "Snipex Alligator", Mesh = nil, T = "SNIPER", Sight = "X4", Fire = "SNIPER", F = {1,0,0}, U = {0,0,-1}, Bp = false, S = { Damage = 150, FireRate = 1.3, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Snipex T-rex", Src = "Snipex T-rex", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {1,0,0}, U = {0,0,-1}, Bp = false, S = { Damage = 150, FireRate = 1.3, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Steyr Scout", Src = "Steyr Scout", Mesh = nil, T = "SNIPER", Sight = "X4", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 105, FireRate = 0.9, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Truvelo CMS 20", Src = "Truvelo CMS 20", Mesh = nil, T = "SNIPER", Sight = "X3", Fire = "SNIPER", F = {1,0,0}, U = {0,0,-1}, Bp = false, S = { Damage = 150, FireRate = 1.3, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Zastava black arrow", Src = "Zastava black arrow", Mesh = nil, T = "SNIPER", Sight = "Sniper", Fire = "SNIPER", F = {1,0,0}, U = {0,0,-1}, Bp = false, S = { Damage = 140, FireRate = 1.1, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 2.8, Range = 2000 } },
	{ N = "Barrett M82A1", Src = "Barrett M82A1", Mesh = nil, T = "AMR", Sight = "Sniper", Fire = "SNIPER", F = {1,0,0}, U = {0,0,-1}, Bp = false, S = { Damage = 110, FireRate = 0.6, ClipSize = 10, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 3.2, Range = 2000 } },
	{ N = "OSV-96", Src = "OSV-96", Mesh = nil, T = "AMR", Sight = "Iron", Fire = "SNIPER", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 110, FireRate = 0.6, ClipSize = 5, SpareAmmo = 150, Headshot = 2.0, Pellets = 1, Reload = 3.2, Range = 2000 } },
	{ N = "Mossberg 590", Src = "Mossberg 590", Mesh = nil, T = "PUMP", Sight = "Iron", Fire = "SG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 15, FireRate = 0.55, ClipSize = 8, SpareAmmo = 250, Headshot = 1.5, Pellets = 12, Reload = 1/2 } },
	{ N = "Spas 12", Src = "Spas 12", Mesh = nil, T = "PUMP", Sight = "Iron", Fire = "SG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 15, FireRate = 1/2, ClipSize = 8, SpareAmmo = 250, Headshot = 1.5, Pellets = 12, Reload = 1/2 } },
	{ N = "Armsel Striker", Src = "Armsel Striker", Mesh = nil, T = "SEMISG", Sight = "Iron", Fire = "SG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 12, FireRate = 0.35, ClipSize = 12, SpareAmmo = 250, Headshot = 1.5, Pellets = 10, Reload = 0.45 } },
	{ N = "Benelli M4", Src = "Benelli M4", Mesh = nil, T = "SEMISG", Sight = "Iron", Fire = "SG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 12, FireRate = 0.32, ClipSize = 7, SpareAmmo = 250, Headshot = 1.5, Pellets = 10, Reload = 0.45 } },
	{ N = "Ithaca Mag-10", Src = "Itacha Mag-10", Mesh = nil, T = "SEMISG", Sight = "Iron", Fire = "SG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 14, FireRate = 0.4, ClipSize = 3, SpareAmmo = 250, Headshot = 1.5, Pellets = 10, Reload = 0.45 } },
	{ N = "AA-12", Src = "AA-12", Mesh = nil, T = "AUTOSG", Sight = "Iron", Fire = "SG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 10, FireRate = 1/5, ClipSize = 20, SpareAmmo = 250, Headshot = 1.5, Pellets = 8, Reload = 2.6 } },
	{ N = "K3", Src = "K3", Mesh = nil, T = "LMG", Sight = "Iron", Fire = "LMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 22, FireRate = 1/12, ClipSize = 100, SpareAmmo = 500, Headshot = 1.7, Pellets = 1, Reload = 4.2 } },
	{ N = "Kodiak LMG", Src = "Model", Mesh = "rbxassetid://9128281727", T = "LMG", Sight = "Iron", Fire = "LMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 24, FireRate = 1/11, ClipSize = 100, SpareAmmo = 500, Headshot = 1.7, Pellets = 1, Reload = 4.2 } },
	{ N = "PKM", Src = "PKM", Mesh = nil, T = "LMG", Sight = "Iron", Fire = "LMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 28, FireRate = 1/10, ClipSize = 100, SpareAmmo = 500, Headshot = 1.7, Pellets = 1, Reload = 4.2 } },
	{ N = "Ultimax 100", Src = "Ultimax 100", Mesh = nil, T = "LMG", Sight = "Iron", Fire = "LMG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 22, FireRate = 1/10, ClipSize = 100, SpareAmmo = 500, Headshot = 1.7, Pellets = 1, Reload = 4.2 } },
	{ N = "Panzerfaust 3", Src = "Panzerfaust 3", Mesh = nil, T = "LAUNCHER", Sight = "Launcher", Fire = "RPG", F = {0,0,1}, U = {1,0,0}, Bp = false, S = { Damage = 200, FireRate = 1/8, ClipSize = 1, SpareAmmo = 1000, Headshot = 1.0, Pellets = 1, Reload = 3.0, Range = 2000 } },
}

-- ════════════════════════════════════════════════════════════
-- 📐 RÈGLES DE FORME (mesurées sur tes armes : AK47, Deagle, Sniper, RPG)
-- repère de l'arme : X = droite, Y = haut, Z = vers l'ARRIÈRE (crosse)
-- ════════════════════════════════════════════════════════════
local LONG_SCALE, PISTOL_SCALE, MAX_LEN = 0.73, 1.15, 9   -- les nouveaux modèles sont ~1,37× plus grands que tes armes
local PISTOL_T = { PISTOL = true, MPISTOL = true, REVOLVER = true }
-- où est la main (part de la longueur, depuis la crosse)
local HAND = { AR = 0.42, BATTLE = 0.42, BURST = 0.42, AUTOSG = 0.42, LMG = 0.42, DMR = 0.40, SMG = 0.40,
	PUMP = 0.40, SEMISG = 0.40, SNIPER = 0.34, AMR = 0.34, LAUNCHER = 0.54 }
local BULLPUP_HAND = 0.58
-- Tool.Grip de TON AK47 (armes longues) et de TON Deagle (pistolets)
local GRIP_LONG = CFrame.new(0.2, -0.4, 0.2, 0.97014, 0, 0.24254, 0, 1, 0, -0.24254, 0, 0.97014)
local GRIP_PISTOL = CFrame.new(0, -0.3, 0.15, 0.94916, 0, 0.31478, -0.00316, 0.99995, 0.00954, -0.31477, -0.01005, 0.94912)
local LABEL = { PISTOL = "Pistolet", MPISTOL = "Pistolet automatique", REVOLVER = "Revolver", SMG = "SMG",
	AR = "Fusil d'assaut", BURST = "Fusil d'assaut (rafale)", BATTLE = "Fusil de combat", DMR = "Fusil de précision",
	SNIPER = "Sniper à verrou", AMR = "Anti-matériel", PUMP = "Fusil à pompe", SEMISG = "Fusil à pompe semi-auto",
	AUTOSG = "Fusil à pompe automatique", LMG = "Mitrailleuse", LAUNCHER = "Lance-roquette" }

local function srcRoot() return workspace:FindFirstChild("new guns and regen coil.") end
local function srcContainer()
	local r = srcRoot()
	return r and r:FindFirstChild("Model")
end
local function meshIdOf(p)
	local ok, v = pcall(function() return p.MeshId end)
	if ok and type(v) == "string" and v ~= "" then return v end
	local ok2, c = pcall(function() return p.MeshContent end)
	if ok2 and c then
		local ok3, u = pcall(function() return c.Uri end)
		if ok3 and type(u) == "string" then return u end
	end
	return ""
end
-- le modèle source d'une arme (les 2 armes appelées « Model » sont reconnues par leur mesh)
local function findSrc(container, row)
	if row.Mesh then
		local id = string.match(row.Mesh, "%d+")
		for _, m in ipairs(container:GetChildren()) do
			if m.Name == row.Src and m:IsA("Model") then
				for _, p in ipairs(m:GetDescendants()) do
					if p:IsA("MeshPart") and string.find(meshIdOf(p), id, 1, true) then return m end
				end
			end
		end
		return nil
	end
	local m = container:FindFirstChild(row.Src)
	return (m and m:IsA("Model")) and m or nil
end

-- boîte englobante des pièces, dans le repère « frame »
local function aabb(parts, frame, scale)
	scale = scale or 1
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = -lo
	for _, p in ipairs(parts) do
		local cf = frame:ToObjectSpace(p.CFrame)
		local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
		local s = p.Size / 2
		local e = Vector3.new(
			math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z,
			math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z,
			math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z)
		lo = lo:Min(cf.Position - e)
		hi = hi:Max(cf.Position + e)
	end
	return lo * scale, hi * scale
end
local function clearJoints(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
	end
end
local function setEnabled(s, on)
	if not pcall(function() s.Enabled = on end) then pcall(function() s.Disabled = not on end) end
end
local function fmtNum(x)
	if type(x) ~= "number" then return tostring(x) end
	if x > 0 and x < 1 then
		local inv = 1 / x
		local r = math.floor(inv + 0.5)
		if r > 1 and math.abs(inv - r) < 1e-4 then return "1/" .. r end
	end
	if x == math.floor(x) then return tostring(math.floor(x)) end
	return string.format("%.4g", x)
end

-- ════════════════════════════════════════════════════════════
-- 📜 PETITS SCRIPTS DE CHAQUE ARME
-- ════════════════════════════════════════════════════════════
local CLIENT_SRC = [==[
-- [NewGuns v1] Client de l'arme : tout vient de ReplicatedStorage ▸ WeaponSystem ▸ GunTypes
-- (animations, tir, visée par TYPE) + le module « Stats » de cette arme. Ne rien changer ici.
local RS = game:GetService("ReplicatedStorage")
local WC = require(RS.WeaponSystem.WeaponController)
local AnimLive = require(RS:WaitForChild("AnimLive"))
local GunTypes = require(RS.WeaponSystem:WaitForChild("GunTypes"))
AnimLive.Setup(WC, script.Parent, GunTypes.Client(script.Parent))
]==]
local SERVER_SRC = [==[
-- [NewGuns v1] Serveur de l'arme : dégâts, cadence et munitions vérifiés par WeaponServer.
local RS = game:GetService("ReplicatedStorage")
local GunTypes = require(RS:WaitForChild("WeaponSystem"):WaitForChild("GunTypes"))
GunTypes.ServerSetup(script.Parent)
]==]
local WELD_SRC = [==[
-- [NewGuns v1] Bras du personnage (3e personne) : la prise en main du TYPE de l'arme.
local RS = game:GetService("ReplicatedStorage")
local WeaponWeld = require(RS.WeaponSystem.WeaponWeld)
local GunTypes = require(RS.WeaponSystem:WaitForChild("GunTypes"))
WeaponWeld.Setup(script.Parent, GunTypes.Weld(script.Parent))
]==]

local function statsSource(row, fire)
	local s = row.S
	local o = {}
	local function add(l) table.insert(o, l) end
	add(string.format("-- 📋 STATS de « %s » — %s · viseur %s   [NewGuns v1]", row.N, LABEL[row.T] or row.T, row.Sight))
	add("-- Change les chiffres ICI : le client ET le serveur relisent ce module (rien d'autre à toucher).")
	add("return {")
	add(string.format("\tType = %q,        -- PISTOL MPISTOL REVOLVER SMG AR BURST BATTLE DMR SNIPER AMR PUMP SEMISG AUTOSG LMG LAUNCHER", row.T))
	add(string.format("\tSight = %q,       -- Iron RedDot Holo X2 X3 X4 Sniper Launcher (visée + sensibilité)", row.Sight))
	add(string.format("\tFire = %q,        -- famille du son de tir (GunTypes.FireSounds)", row.Fire))
	add(string.format("\tDamage = %s,        -- dégâts par balle%s", fmtNum(s.Damage), (s.Pellets or 1) > 1 and " (par PLOMB)" or ""))
	add(string.format("\tFireRate = %s,      -- secondes entre deux tirs", fmtNum(s.FireRate)))
	add(string.format("\tClipSize = %s, SpareAmmo = %s,   -- chargeur / réserve", fmtNum(s.ClipSize), fmtNum(s.SpareAmmo)))
	add(string.format("\tHeadshot = %s,      -- multiplicateur de dégâts à la tête", fmtNum(s.Headshot)))
	add(string.format("\tPellets = %s,       -- plombs par tir", fmtNum(s.Pellets or 1)))
	add(string.format("\tReload = %s,        -- secondes de rechargement%s", fmtNum(s.Reload),
		(row.T == "PUMP" or row.T == "SEMISG") and " (PAR CARTOUCHE)" or ""))
	add(string.format("\tRange = %s,", fmtNum(s.Range or 1000)))
	if s.BurstCount then
		add(string.format("\tBurstCount = %s, BurstDelay = %s,   -- coups par rafale / pause entre deux rafales", fmtNum(s.BurstCount), fmtNum(s.BurstDelay or 0.3)))
	end
	if fire then
		add("\t-- 🔊 sons : ceux de tes armes (aucun nouveau son). Change l'Id pour changer le son de tir.")
		add(string.format("\tSounds = { Fire = { Id = %q, Volume = %s } },", fire.Id, fmtNum(fire.Volume or 0.5)))
	end
	add("\t-- réglages fins optionnels : ADS = { FOV = 55 }, Client = { Feel = { CamUp = 1 } }")
	add("}")
	return table.concat(o, "\n")
end

-- ════════════════════════════════════════════════════════════
-- 💚 REGEN COIL (script serveur)
-- ════════════════════════════════════════════════════════════
local REGEN_SRC = [==[
-- 💚 REGEN COIL — version serveur (anti-cumul, anti-triche)   [NewGuns v1]
-- Tant que le coil est TENU en main : +3 PV par seconde (par pas de 0,5 s), jamais au-dessus
-- du maximum. Tout est décidé ICI, côté serveur : le client ne peut rien changer.
-- Même principe que ton Speed Coil : un attribut sur le Humanoid empêche deux coils de soigner
-- en même temps, et tout s'arrête au rangement, à la mort ou si l'outil disparaît.
local HEAL_PER_SEC = 3     -- PV rendus par seconde
local STEP = 0.5           -- un petit soin toutes les 0,5 s

local tool = script.Parent
local handle = tool:WaitForChild("Handle")
local sound = handle:FindFirstChild("CoilSound")
local fx = handle:FindFirstChild("RegenFX")
local ACTIVE = "RegenCoil_Active"                       -- attribut du Humanoid : quel coil soigne
local myId = game:GetService("HttpService"):GenerateGUID(false)
local gen = 0
local current = nil

local function setFx(on) if fx then fx.Enabled = on end end

local function stop()
	gen += 1
	setFx(false)
	local hum = current
	current = nil
	if hum and hum:GetAttribute(ACTIVE) == myId then hum:SetAttribute(ACTIVE, nil) end
end

tool.Equipped:Connect(function()
	local char = tool.Parent
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	stop()
	gen += 1
	local my = gen
	current = hum
	hum:SetAttribute(ACTIVE, myId)   -- le dernier coil sorti est le seul qui soigne
	if sound then sound:Play() end
	hum.Died:Once(function() if my == gen then stop() end end)
	task.spawn(function()
		while true do
			task.wait(STEP)   -- on attend AVANT de soigner : sortir/ranger vite ne rend rien
			if my ~= gen or tool.Parent ~= char or hum.Parent ~= char or hum.Health <= 0 then break end
			if hum:GetAttribute(ACTIVE) ~= myId then break end
			local healing = hum.Health < hum.MaxHealth
			setFx(healing)   -- ✨ particules vertes seulement quand on soigne vraiment
			if healing then
				hum.Health = math.min(hum.MaxHealth, hum.Health + HEAL_PER_SEC * STEP)
			end
		end
		if my == gen then stop() end
	end)
end)
tool.Unequipped:Connect(stop)
tool.AncestryChanged:Connect(function(_, parent)
	if parent == nil then stop() end
end)
]==]

local function makeRegenFX(handle)
	local e = Instance.new("ParticleEmitter")
	e.Name = "RegenFX"
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(Color3.fromRGB(120, 255, 140), Color3.fromRGB(40, 200, 90))
	e.LightEmission = 0.7
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.7, 1.1)
	e.Rate = 14
	e.Speed = NumberRange.new(1.5, 2.5)
	e.SpreadAngle = Vector2.new(35, 35)
	e.Acceleration = Vector3.new(0, 2, 0)
	e.EmissionDirection = Enum.NormalId.Top
	e.Enabled = false
	e:SetAttribute("InstalledBy", ID)
	e.Parent = handle
	return e
end

-- ════════════════════════════════════════════════════════════
-- 🔧 FABRICATION D'UNE ARME
-- ════════════════════════════════════════════════════════════
local function buildGun(row, container, T, GT)
	local AK, RPG = T.AK, T.RPG
	local src = findSrc(container, row)
	assert(src, "modèle source « " .. row.Src .. " » introuvable")
	local parts = {}
	for _, p in ipairs(src:GetDescendants()) do
		if p:IsA("BasePart") then table.insert(parts, p) end
	end
	assert(#parts > 0, "aucune pièce dans le modèle source")

	-- 1) repère de l'arme (canon devant, dessus en haut), centré sur la boîte
	local wlo, whi = aabb(parts, CFrame.new())
	local c = (wlo + whi) / 2
	local fwd = Vector3.new(row.F[1], row.F[2], row.F[3])
	local up = Vector3.new(row.U[1], row.U[2], row.U[3])
	local F = CFrame.lookAt(c, c + fwd, up)
	local lo0, hi0 = aabb(parts, F)
	local len0 = hi0.Z - lo0.Z
	local s = PISTOL_T[row.T] and PISTOL_SCALE or LONG_SCALE
	if len0 * s > MAX_LEN then s = MAX_LEN / len0 end
	local lo, hi = lo0 * s, hi0 * s
	local L, Hgt = hi.Z - lo.Z, hi.Y - lo.Y
	local rear, front = hi.Z, lo.Z

	-- 2) pièces copiées, remises droites et à l'échelle (repère de l'arme = monde)
	local body = Instance.new("Model")
	body.Name = "Body"
	local glass = {}
	for _, p in ipairs(parts) do
		local rel = F:ToObjectSpace(p.CFrame)
		local np = p:Clone()
		clearJoints(np)
		for _, ch in ipairs(np:GetChildren()) do
			if ch:IsA("Script") or ch:IsA("LocalScript") then ch:Destroy() end
		end
		np.Size = p.Size * s
		np.CFrame = CFrame.new(rel.Position * s) * rel.Rotation
		np.Anchored = false
		np.CanCollide = false
		np.CanTouch = false
		np.Massless = true
		np.Parent = body
		if p.Material == Enum.Material.Glass then table.insert(glass, np) end
	end

	-- 3) dessus de la carcasse (sous la lunette s'il y en a une)
	local top = hi.Y
	local glo, ghi = nil, nil
	if #glass > 0 then
		local high = {}
		for _, g in ipairs(glass) do
			local a, b = aabb({ g }, CFrame.new())
			if ((a.Y + b.Y) / 2 - lo.Y) / math.max(Hgt, 1e-3) > 0.6 then table.insert(high, g) end
		end
		if #high > 0 then
			glo, ghi = aabb(high, CFrame.new())
			top = glo.Y - 0.05
		end
	end

	-- 4) Handle (main), canon, repère d'œil
	local isPistol = PISTOL_T[row.T] == true
	local handlePos, muzzle
	if isPistol then
		handlePos = Vector3.new(0, top - 0.50 * Hgt, rear - 0.50 * L)
		muzzle = Vector3.new(0, top - 0.15 * Hgt, front)
	else
		local frac = row.Bp and BULLPUP_HAND or (HAND[row.T] or 0.42)
		local hand = Vector3.new(0, top - 0.80, rear - frac * L)
		handlePos = hand + Vector3.new(-0.2, 0.4, -0.2)
		muzzle = Vector3.new(0, top - 0.30, front)
	end
	local eye, back, rx
	if glo then   -- lunette / point rouge : au centre du verre, à l'arrière du verre
		eye = Vector3.new(0, (glo.Y + ghi.Y) / 2, ghi.Z)
		back, rx = 0.25, 0
	elseif isPistol then
		eye = Vector3.new(0, top + 0.03, rear - 0.08 * L)
		back, rx = 0.8, 0
	elseif row.Sight ~= "Iron" and row.Sight ~= "Launcher" then   -- lunette sans verre repéré
		eye = Vector3.new(0, hi.Y - 0.10, rear - 0.30 * L)
		back, rx = 0.25, 0
	else
		eye = Vector3.new(0, top + 0.06, rear - (row.Bp and 0.45 or 0.25) * L)
		back, rx = 0.25, -1
	end

	local handle = AK.Handle:Clone()
	clearJoints(handle)
	handle.Name = "Handle"
	handle.CFrame = CFrame.new(handlePos)
	handle.Anchored = false
	handle.CanCollide = false
	handle.Transparency = 1

	local flashT = (row.T == "LAUNCHER") and RPG or AK
	local flash = flashT.Flash:Clone()
	clearJoints(flash)
	flash.Name = "Flash"
	flash.CFrame = CFrame.new(muzzle) * flashT.Handle.CFrame:ToObjectSpace(flashT.Flash.CFrame).Rotation
	flash.Anchored = false
	flash.CanCollide = false
	flash.Massless = true

	local tool = Instance.new("Tool")
	tool.Name = row.N
	tool.Grip = isPistol and GRIP_PISTOL or GRIP_LONG
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = (LABEL[row.T] or row.T) .. " · " .. row.N
	tool:SetAttribute("GunType", row.T)
	tool:SetAttribute("GunSight", row.Sight)
	tool:SetAttribute("NewGuns", 1)

	handle.Parent = tool
	flash.Parent = tool
	local holder = Instance.new("Model")   -- même nom que chez ton RPG (« Part »)
	holder.Name = "Part"
	body.Parent = holder
	holder.Parent = tool

	-- 🚀 lance-roquette : la roquette de TON RPG, posée dans le tube
	if row.T == "LAUNCHER" then
		local mis = RPG.Part:FindFirstChild("Missile")
		assert(mis, "RPG ▸ Part ▸ Missile introuvable")
		local m = mis:Clone()
		clearJoints(m)
		local rot = RPG.Handle.CFrame:ToObjectSpace(mis:GetPivot()).Rotation
		m:PivotTo(CFrame.new(muzzle) * rot)
		local size = m:GetExtentsSize()
		local mlen = math.max(size.X, size.Y, size.Z)
		local bb = m:GetBoundingBox()
		local want = Vector3.new(0, muzzle.Y, front + 0.25 * mlen)
		m:PivotTo(m:GetPivot() + (want - bb.Position))
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then d.Anchored = false; d.CanCollide = false; d.Massless = true end
		end
		m.Parent = holder
	end

	-- 5) tout est soudé au Handle (vraies Welds : le viewmodel les garde)
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") and d ~= handle then
			local w = Instance.new("Weld")
			w.Name = "GunWeld"
			w.Part0 = handle
			w.Part1 = d
			w.C0 = handle.CFrame:ToObjectSpace(d.CFrame)
			w.Parent = d
		end
	end

	-- 6) visée : repère d'œil (coordonnées du Handle) + AimPoint en secours
	local e = eye - handlePos
	local vals = { e.X, e.Y, e.Z, rx, 0, 0, back }
	local keys = { "SightX", "SightY", "SightZ", "SightRX", "SightRY", "SightRZ", "SightBack" }
	for i = 1, 7 do tool:SetAttribute(keys[i], vals[i]) end
	tool:SetAttribute("SightOn", true)
	tool:SetAttribute("SightDefault", string.format("%.4f,%.4f,%.4f,%.2f,0,0,%.2f", e.X, e.Y, e.Z, rx, back))
	local ap = Instance.new("Attachment")
	ap.Name = "AimPoint"
	ap.Position = e
	ap.Parent = handle

	-- 7) objets réseau / HUD de ton AK47 (le RPG pour le lance-roquette)
	local rcv = Instance.new("RemoteEvent")
	rcv.Name = "Receiver"
	rcv.Parent = tool
	local hud = AK:FindFirstChild("WeaponHud")
	if hud then hud:Clone().Parent = tool end
	local rec = flashT:FindFirstChild("Recoil") or AK:FindFirstChild("Recoil")
	if rec and rec:IsA("Animation") then rec:Clone().Parent = tool end

	-- 8) Stats + scripts
	local fire = GT and GT.FireSounds and GT.FireSounds[row.Fire] or nil
	local st = Instance.new("ModuleScript")
	st.Name = "Stats"
	st.Source = statsSource(row, fire)
	st.Parent = tool
	local cl = Instance.new("LocalScript")
	cl.Name = "GunClient"
	cl.Source = CLIENT_SRC
	cl.Parent = tool
	local sv = Instance.new("Script")
	sv.Name = "GunServer"
	sv.Source = SERVER_SRC
	sv.Parent = tool
	local wd = Instance.new("Script")
	wd.Name = "GunWeld"
	wd.Source = WELD_SRC
	wd.Parent = tool

	-- 9) sons posés tout de suite dans le Handle (le serveur les revérifie au jeu)
	if GT and GT.EnsureSounds then
		local S = {}
		for k, v in pairs(row.S) do S[k] = v end
		S.Type, S.Sight, S.Fire = row.T, row.Sight, row.Fire
		if fire then S.Sounds = { Fire = { Id = fire.Id, Volume = fire.Volume } } end
		pcall(GT.EnsureSounds, tool, S)
	end
	return tool, s
end

-- ════════════════════════════════════════════════════════════
local function templates()
	local AK = SS:FindFirstChild("AK47")
	local RPG = SS:FindFirstChild("RPG")
	if not (AK and AK:IsA("Tool") and AK:FindFirstChild("Handle") and AK:FindFirstChild("Flash")) then
		return nil, "ServerStorage ▸ AK47 (avec Handle et Flash) introuvable : il sert de modèle."
	end
	if not (RPG and RPG:IsA("Tool") and RPG:FindFirstChild("Handle") and RPG:FindFirstChild("Flash")
		and RPG:FindFirstChild("Part") and RPG.Part:FindFirstChild("Missile")) then
		return nil, "ServerStorage ▸ RPG (avec Handle, Flash, Part ▸ Missile) introuvable : il sert de modèle au lance-roquette."
	end
	return { AK = AK, RPG = RPG }
end

local H = {}
function H.prepare(reverse)
	local folder = SS:FindFirstChild("NewGuns")
	local coil = SS:FindFirstChild("RegenCoil")
	local mineF = folder ~= nil and folder:GetAttribute("InstalledBy") == ID
	local mineC = coil ~= nil and coil:GetAttribute("InstalledBy") == ID
	if reverse then
		return { installed = mineF or mineC, lines = {} }
	end
	if folder and not mineF then
		return { err = "ServerStorage ▸ NewGuns existe déjà et n'a pas été créé par cet installeur. Renomme-le, puis relance." }
	end
	if coil and not mineC then
		return { err = "ServerStorage ▸ RegenCoil existe déjà et n'a pas été créé par cet installeur. Renomme-le, puis relance." }
	end
	if mineF or mineC then
		return { installed = true, lines = { "🔫 armes déjà fabriquées (ServerStorage ▸ NewGuns)" } }
	end
	local container = srcContainer()
	if not container then
		return { err = "Workspace ▸ « new guns and regen coil. » ▸ Model introuvable (les modèles des nouvelles armes)." }
	end
	if not srcRoot():FindFirstChild("RegenCoil") then
		return { err = "Workspace ▸ « new guns and regen coil. » ▸ RegenCoil introuvable." }
	end
	local T, terr = templates()
	if not T then return { err = terr } end
	local found, missing = 0, {}
	for _, row in ipairs(ROWS) do
		if findSrc(container, row) then found += 1 else table.insert(missing, row.N) end
	end
	local lines = { string.format("🔫 fabriquera %d arme(s) dans ServerStorage ▸ NewGuns (%d modèle(s) trouvé(s) sur %d)",
		found, found, #ROWS) }
	if #missing > 0 then table.insert(lines, "[ERREUR] modèle(s) introuvable(s) (sautés) : " .. table.concat(missing, ", ")) end
	if not RS:FindFirstChild("WeaponSounds") then
		table.insert(lines, "⚠️ ReplicatedStorage ▸ WeaponSounds introuvable : les sons de rechargement seront muets")
	end
	table.insert(lines, "💚 copiera le Regen Coil dans ServerStorage ▸ RegenCoil (nouveau script serveur)")
	return { installed = false, lines = lines }
end

function H.apply()
	local out = {}
	local function log(l) table.insert(out, l) end
	local container = srcContainer()
	local T = assert(templates())
	local GT = nil
	local okG, resG = pcall(function()
		return require(RS:WaitForChild("WeaponSystem"):WaitForChild("GunTypes", 5))
	end)
	if okG and type(resG) == "table" then GT = resG
	else log("[ERREUR] GunTypes illisible (" .. tostring(resG) .. ") : les sons seront posés au lancement du jeu") end

	local folder = Instance.new("Folder")
	folder.Name = "NewGuns"
	folder:SetAttribute("InstalledBy", ID)
	folder:SetAttribute("InstalledAt", os.date("%Y-%m-%d %H:%M"))
	local okN, bad = 0, 0
	for _, row in ipairs(ROWS) do
		local ok, tool, sc = pcall(buildGun, row, container, T, GT)
		if ok and tool then
			tool.Parent = folder
			okN += 1
			log(string.format("[OK] %-28s %-9s viseur %-8s échelle %.2f", row.N, row.T, row.Sight, sc))
		else
			bad += 1
			log("[ERREUR] " .. row.N .. " : " .. tostring(tool))
		end
	end
	folder.Parent = SS

	-- 💚 Regen Coil
	local okC, errC = pcall(function()
		local srcCoil = srcRoot():FindFirstChild("RegenCoil")
		local coil = srcCoil:Clone()
		for _, d in ipairs(coil:GetDescendants()) do
			if d:IsA("Script") or d:IsA("LocalScript") then
				setEnabled(d, false)   -- ancien script : désactivé, PAS supprimé
				d:SetAttribute("DisabledBy", ID)
			end
		end
		local h = coil:FindFirstChild("Handle")
		assert(h, "le Regen Coil n'a pas de Handle")
		makeRegenFX(h)
		pcall(function() coil.CanBeDropped = false end)
		local ns = Instance.new("Script")
		ns.Name = "new regen"
		ns.Source = REGEN_SRC
		ns.Parent = coil
		coil.Name = "RegenCoil"
		coil:SetAttribute("InstalledBy", ID)
		coil.Parent = SS
	end)
	if okC then log("[OK] Regen Coil → ServerStorage ▸ RegenCoil (script « new regen », ancien script désactivé)")
	else log("[ERREUR] Regen Coil : " .. tostring(errC)) end

	table.insert(out, 1, string.format("🔫 RÉSUMÉ : %d arme(s) fabriquée(s), %d erreur(s) · Regen Coil %s",
		okN, bad, okC and "OK" or "ERREUR"))
	return out
end

function H.revert()
	local out = {}
	local folder = SS:FindFirstChild("NewGuns")
	if folder and folder:GetAttribute("InstalledBy") == ID then
		folder.Parent = nil
		table.insert(out, "🗑️ retiré : ServerStorage ▸ NewGuns (Ctrl+Z pour annuler)")
	end
	local coil = SS:FindFirstChild("RegenCoil")
	if coil and coil:GetAttribute("InstalledBy") == ID then
		coil.Parent = nil
		table.insert(out, "🗑️ retiré : ServerStorage ▸ RegenCoil")
	end
	return out
end

return H
