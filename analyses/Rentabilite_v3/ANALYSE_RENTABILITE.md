# Rentabilité v3 — avec tes stats Roblox (achats + Creator Rewards + pubs)

## Ce que j'ai fait (en gros)
- Pris tes stats moyennes : 39 795 joueurs/jour, 0,60 % de payeurs, 45,9 R$ par payeur, Creator Rewards 2 625 R$/jour, 22 481 pubs/jour, 17 341 h de jeu/jour.
- Lu dans le code du jeu :
  - tous les gains de points ;
  - les vrais prix (x2/VIP 499) ;
  - le coût du stock UGC.
- Calculé l'argent qui entre par jour et le nombre de points créés par jour. J'en ai déduit **le nombre max d'UGC que tu peux laisser sortir par jour** en gardant 30 % de marge.

## Pourquoi c'est fiable
- Les entrées d'argent viennent de **tes chiffres Roblox**, pas d'estimations.
- Les coûts viennent **du code du jeu** (UGC_CONFIG, récompenses, multiplicateurs).
- Ce qui reste incertain est marqué ❓. Ce sont des chiffres que tu peux lire toi-même (voir « À faire »).

## 1. Ce que le jeu rapporte par jour

| Source | Par jour | Par mois |
|---|---|---|
| Achats en jeu (239 payeurs × 45,9 R$) | **10 960 R$** | 329 000 R$ |
| Creator Rewards (moyenne 3 mois, ~4 000 ces dernières semaines) | **2 625 R$** | 79 000 R$ |
| Pubs (22 481 vues) | ❓ (montant non visible sur tes captures) | ❓ |
| **Total (sans les pubs)** | **≈ 13 600 R$** | **≈ 408 000 R$** |

Je suppose que les « 45,9 R$ » sont des R$ déjà nets, ce que Roblox affiche d'habitude. Si c'était le prix payé par le joueur (avant la part de Roblox), les achats rapporteraient 7 670 R$/jour au lieu de 10 960.

## 2. La règle qui décide tout

Avec une marge de 30 %, les UGC qui sortent ne doivent pas coûter plus de **70 % de ce qui entre**, soit **≈ 9 500 R$/jour**.

👉 Tu peux laisser sortir au maximum **≈ 95 UGC normales par jour**. Une emissive compte comme 5 normales.
- À ce rythme, ton stock (4 970 + 70) dure **≈ 56 jours**.
- Si tu en sors plus, tu perds de la marge. Si tu en sors plus de ~136 par jour (100 % du revenu), **tu perds de l'argent**.

Le nombre d'UGC sorties par jour se lit déjà dans **admin panel → ECONOMY STATS**. C'est **le chiffre n°1 à surveiller**.

## 3. Les points créés chaque jour (ce que tu « dois » en UGC)

| Source | Points/jour | Coût si tout finit en UGC normales |
|---|---|---|
| Gain passif (17 341 h × 1 pt/s × bonus moyen ~1,15) | ~72 M | ~3 600 R$ |
| Pubs (22 481 × 1 000) | 22,5 M | 1 124 R$ |
| Quêtes, checkpoints, kills, spin, daily (13 098 joueurs qui reviennent) | ❓ 130 à 520 M | 6 500 à 26 000 R$ |

Le point dangereux, c'est la dernière ligne :
- les joueurs qui reviennent gagnent en moyenne **10 000 points/jour** : ça va, 65 UGC/jour ;
- ils gagnent **20 000 points/jour** : c'est la limite ;
- ils gagnent **40 000 points/jour** : **tu perds**.

Les joueurs qui ne restent pas (D7 = 1,36 %) n'atteignent jamais 2M : leurs points ne te coûtent rien. C'est pour ça que tu n'es probablement pas en perte aujourd'hui.

## 4. Les pubs

- Chaque pub donne 1 000 points, qui valent 0,05 R$ d'UGC normale.
- Pour être rentable avec 30 % de marge, il faut **au moins 71 R$ gagnés pour 1 000 pubs vues**, soit 1 600 R$/jour avec tes 22 481 vues.
- Si tes gains de pubs sont plus bas, baisse la récompense à 500 points.

## 5. Tes stats comparées aux autres jeux (percentiles Roblox)

| Stat | Toi | Position | Verdict |
|---|---|---|---|
| Temps de jeu moyen | 25,4 min | 84e | ✅ très bon |
| Rétention J1 / J7 | 10,9 % / 1,36 % | 84e | ✅ très bon |
| Taux de payeurs | 0,60 % | 72e | ✅ bon |
| **Dépense par payeur** | **45,9 R$** | **55e** | ⚠️ moyen, ton point faible (top 10 % = 132 R$) |
| Play-through | 1,33 % | 42e | ⚠️ un peu bas |

Le revenu par joueur et par jour est de 0,28 R$ en achats, et de 0,34 R$ avec les Creator Rewards.

## 6. Ce qui est bien ✅
- Les packs de points et les boosts sont très rentables : chaque point vendu te rapporte 3 à 20 fois son coût en UGC.
- La rétention et le temps de jeu sont dans le top 16 %, ce qui fait monter les Creator Rewards (+290 %).
- Le taux de payeurs est au-dessus de la moyenne.
- Le revenu actuel (~13 600 R$/jour) couvre largement le rythme normal de sortie des UGC.

## 7. Ce qui est mal ⚠️
1. **L'emissive est trop bon marché :** elle coûte 5× une normale mais ne demande que 3× les points.
2. **L'AFK n'a pas de limite**, donc les pass à vie deviennent perdants pour les gros joueurs AFK 24h/24.
3. **Les points gratuits sont élevés :** une UGC normale en 9 jours de farm complet gratuit.
4. **Les payeurs dépensent peu (45,9 R$)** alors que beaucoup de gens paient : il manque des offres plus chères et attirantes.
5. **On ne voit pas** combien de points sont créés par jour ni combien rapportent les pubs : c'est l'angle mort principal.

## 8. Ce que tu devrais faire (dans l'ordre)
1. **Regarder ECONOMY STATS :**
   - nombre d'UGC sorties par jour : moins de 95 = OK, au-dessus = danger ;
   - % payé en Robux : plus de 41 % = OK.
2. **Lire tes gains de pubs** (Creator Dashboard → Ads → revenus) : moins de 71 R$ pour 1 000 vues → pub à 500 points.
3. **Emissive : 6M → 15M points.** Ça ne gêne presque personne (70 copies seulement) et ça supprime la plus grosse perte par point.
4. **Limiter l'AFK :** après 8 h dans la journée, gain passif ÷ 4. Les joueurs normaux (25 min en moyenne) ne le verront jamais.
5. **Faire monter la dépense par payeur :**
   - un « starter pack » unique (par exemple x2 + 500k points + spin, autour de 199 R$) ;
   - un gros pack de points (par exemple 10M pour 1 999 R$) ;
   - ta conversion est déjà bonne, c'est la dépense par payeur qui manque.
6. **Normale à 3M points :** seulement si ECONOMY STATS montre plus de 95 UGC/jour ou moins de 41 % payé. Sinon, garde 2M : c'est ce qui fait revenir les joueurs.
7. **Ajouter un compteur** « points créés par jour, par source » + « total des points en circulation » dans l'admin panel, pour remplacer les ❓ par des vrais chiffres.

## Hypothèses
- Roblox te reverse 70 % des achats.
- Les stats sont des moyennes sur 7 jours, telles que tu me les as envoyées.
- Le coût du stock est de 100 R$ par copie normale et 500 R$ par emissive.
- Une copie de chaque UGC maximum par joueur.
