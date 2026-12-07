		sectionLabel(body, 7, "TEXTE (1500 CARACTÈRES MAX)")
		field(body, 8, {
			key = "body", value = d.body, max = 1500, multiline = true, accent = BELL,
			saveText = saveText,
			placeholder = "Ce que voit le joueur...",
		})
		note(body, 9, "Entrée pour aller à la ligne. Mise en forme RichText possible :\n"
			.. "  <b>gras</b>   ·   <i>italique</i>   ·   "
			.. "<font color=\"#FFD24A\">couleur</font>\n\n"
			.. "L'aperçu plus bas se met à jour dès que tu cliques ailleurs.", C.TEXT_DIM)