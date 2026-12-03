	-- [ChatFix v1] Avant : Players:GetNameFromUserIdAsync(userId) = une requête internet
	--   à CHAQUE message reçu ou envoyé. Ce rappel doit répondre tout de suite : la requête
	--   bloquait l'affichage du message (mini freeze, surtout sur téléphone avec un réseau
	--   plus lent). Le nom est déjà connu du jeu : on le lit directement, sans attendre.
	local senderPlayer = Players:GetPlayerByUserId(userId)
	local senderName = (senderPlayer and senderPlayer.Name) or message.TextSource.Name
