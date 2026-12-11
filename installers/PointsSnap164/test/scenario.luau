delayed = {}  -- le nettoyeur planifié au démarrage est lancé à la main plus bas
-- 1) petit joueur (150 000) → aucune écriture
local w0 = WRITES
local small = mkPlayer(1, 150000); join(small); leave(small)
check("< 200 000 : aucune écriture", WRITES == w0 and rec(1) == nil)
-- 2) gros joueur (31 janvier) → 1 photo, expire le 3 mars (31 fév n'existe pas, comme le calendrier)
local big = mkPlayer(2, 500000, 3); join(big)
check("≥ 200 000 : 1 photo", n(2) == 1 and rec(2).s[1].p == 500000 and rec(2).s[1].r == 3)
check("expiration 31/01 → 03/03", ymd(rec(2).s[1].x) == "2027-03-03", ymd(rec(2).s[1].x))
check("index d'expiration posé", Index.data["2"] == rec(2).s[1].x)
-- 3) il revient le même jour (autre serveur) → rien
leave(big); w0 = WRITES; local o0 = ORD_WRITES
big = mkPlayer(2, 500000, 3); join(big); leave(big)
check("même jour : 0 écriture", WRITES == w0 and ORD_WRITES == o0 and n(2) == 1)
-- 4) 2 jours après, mêmes points → rien (la photo d'avant prouve déjà)
advance(2); w0 = WRITES; big = mkPlayer(2, 500000, 3); join(big); leave(big)
check("mêmes points < 7 j : 0 écriture", WRITES == w0 and n(2) == 1)
-- 5) jour 3, points changés → nouvelle photo
advance(1); big = mkPlayer(2, 450000, 3); join(big); leave(big)
check("points changés : nouvelle photo", n(2) == 2 and rec(2).s[2].p == 450000)
-- 6) jour 12, mêmes points mais dernière photo vieille de 9 j → nouvelle photo
advance(9); big = mkPlayer(2, 450000, 3); join(big); leave(big)
check("mêmes points ≥ 7 j : nouvelle photo", n(2) == 3)
-- 7) 5 mars → expire le 5 avril (jour pour jour)
local march = mkPlayer(3, 900000)
local save = NOW; NOW = realTime({year = 2027, month = 3, day = 5, hour = 10})
join(march); leave(march)
check("expiration 05/03 → 05/04", ymd(rec(3).s[1].x) == "2027-04-05", ymd(rec(3).s[1].x))
NOW = save
-- 8) la fiche admin : la plus récente d'abord
local prof = G.PointsSnap.Profile(2)
check("fiche admin : récente d'abord", #prof.list == 3 and prof.list[1].p == 450000 and prof.list[3].p == 500000)
-- 9) le 3 mars : la 1re photo (31/01) a expiré ; le joueur n'est pas revenu → le nettoyeur la retire
NOW = realTime({year = 2027, month = 3, day = 3, hour = 15})
check("fiche admin : photos expirées cachées (31/01 et 03/02 → 03/03)", #G.PointsSnap.Profile(2).list == 1)
schedule_ok = true
-- lance le nettoyeur (planifié au démarrage)
local before = n(2)
-- le script a planifié un essai : on le relance via un nouveau démarrage simulé
setfenv(loadstring(SRC), env)(); runDelayed(); delayed = {}
check("nettoyeur : photos expirées supprimées", n(2) == 1 and before == 3, n(2) .. " restantes")
check("index mis à jour (prochaine expiration)", Index.data["2"] == rec(2).s[1].x, ymd(Index.data["2"]))
check("nettoyage marqué « fait aujourd'hui »", Meta.data.cleaner and Meta.data.cleaner.done == day(NOW))
-- 10) un 2e serveur le même jour → ne refait rien
w0 = WRITES; game.JobId = "B"; setfenv(loadstring(SRC), env)(); runDelayed(); delayed = {}
check("2e serveur même jour : rien", WRITES == w0)
-- 11) un mois plus tard (toutes expirées, joueur jamais revenu) → fiche ET index effacés
NOW = realTime({year = 2027, month = 5, day = 1, hour = 15}); game.JobId = "C"
setfenv(loadstring(SRC), env)(); runDelayed(); delayed = {}
check("tout expiré : fiche effacée", rec(2) == nil and Index.data["2"] == nil and rec(3) == nil and Index.data["3"] == nil)
-- 12) bail : un autre serveur nettoie déjà (bail valide) → on ne touche à rien
Store.data.u_9 = {v = 1, s = {{d = 1, x = 2, p = 300000}}}; Index.data["9"] = 2
advance(1); Meta.data.cleaner = {job = "X", untilT = NOW + 300}; game.JobId = "D"
setfenv(loadstring(SRC), env)(); runDelayed(); delayed = {}
check("bail d'un autre serveur respecté", rec(9) ~= nil)
-- 13) bail expiré (serveur fermé en plein nettoyage) → repris
Meta.data.cleaner = {job = "X", untilT = NOW - 1}
setfenv(loadstring(SRC), env)(); runDelayed(); delayed = {}
check("bail expiré : nettoyage repris", rec(9) == nil and Index.data["9"] == nil)
-- 14) joueur qui part avant la fin du délai → rien
local quick = mkPlayer(4, 800000); table.insert(Players.list, quick); PlayerAdded:Fire(quick); quick:SetAttribute("LoadedAt", NOW); leave(quick); runDelayed()
check("parti avant la photo : rien", rec(4) == nil)
print(string.format("== %d PASS / %d FAIL", P_, F_))
