		-- [Fixes128] Le texte se construit en BLOCS. Un ancien texte reste
		-- modifiable comme avant, avec un bouton pour passer aux blocs.
		if d.body ~= "" and not WNB.parse(d.body) then
			sectionLabel(body, 7, "TEXTE (ANCIEN FORMAT)")
			field(body, 8, {
				key = "body", value = d.body, max = WNB.MAX, multiline = true, accent = BELL,
				saveText = saveText,
				placeholder = "Ce que voit le joueur...",
			})
			bigBtn(body, 9, "✨ PASSER AU TEXTE EN BLOCS", CYAN, Color3.fromRGB(40, 110, 150), function()
				local t = d.body:gsub("<br%s*/?>", "\n"):gsub("<[^>]+>", "")
				t = t:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", "\""):gsub("&apos;", "'"):gsub("&amp;", "&")
				S.blk = { { type = "text", color = "", size = 0, text = t } }
				S.blkFor = d
				d.body = WNB.encode(S.blk)
				local over = #d.body - WNB.MAX
				if over > 0 then
					S.blk[1].text = t:sub(1, #t - over)
					d.body = WNB.encode(S.blk)
				end
				S.dirty = true
				if S.saveLbl and S.saveLbl.Parent then S.saveLbl.Text = saveText end
				screen(false)
			end, C.BG_BLACK)
		else
			sectionLabel(body, 7, "TEXTE — EN BLOCS")
			blockEditor(body, 8, d, saveText)
			note(body, 9, "Chaque bloc a :\n"
				.. "  • un TYPE : Titre, Sous-titre, Texte, Important (encadré), Liste "
				.. "(une ligne = une puce), Petit, Ligne (séparateur)\n"
				.. "  • une COULEUR : A = la couleur normale du type\n"
				.. "  • une TAILLE : XS à XL (M = normale)\n\n"
				.. "▲ ▼ pour déplacer un bloc · ✕ deux fois pour le supprimer.\n"
				.. "L'aperçu plus bas se met à jour dès que tu cliques ailleurs.", C.TEXT_DIM)
		end