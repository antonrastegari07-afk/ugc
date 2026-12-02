	if st.active and st.active <= st.now then st.ended = st.active ; st.active = nil end -- [SubPopup v7] garde la date de fin passée
	do   -- [SubPopup v7] a-t-il déjà eu cet abonnement (historique de paiements) ?
		local h = inf and type(inf.hist) == "table" and inf.hist[k]
		st.hasHist = type(h) == "table" and #h > 0
	end
