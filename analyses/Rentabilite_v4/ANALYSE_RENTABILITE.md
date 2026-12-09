# Rentabilité v4 — avec la rétention (modèle par cohortes)

## Ce que j'ai fait
- J'ai construit une **courbe de rétention** à partir de tes stats : J1 10,52 %, J7 1,18 %, J30 0,40 %.
  - J'ai prolongé la courbe au-delà de 30 jours avec la même pente. C'est prudent : ça compte plus de joueurs fidèles que la réalité, donc plus de coûts.
  - Résultat : J60 0,24 %, J90 0,18 %, J180 0,11 %, J365 0,06 %.
- J'ai suivi **chaque jour de nouveaux joueurs** (26 704/jour) sur un an. Un joueur qui reste joue 6 jours sur 10.
- J'ai compté **qui atteint vraiment 2M points**, et quand. Ceux qui partent avant ne coûtent rien. Ça répond à « pas tous les joueurs sont récompensés ».
- J'ai comparé le coût des UGC qui sortent avec ce qui entre : achats + Creator Rewards + pubs à 0,3–0,5 pub par joueur et par jour.

## Pourquoi c'est solide
- La rétention, les joueurs et l'argent viennent de **tes stats Roblox**.
- Les gains de points et les coûts viennent **du code du jeu**.
- La seule inconnue, c'est **E** : les points gagnés par jour de jeu par un joueur qui reste. Je donne le résultat pour plusieurs valeurs de E.
  - Ma meilleure estimation est E ≈ **30 000**.
  - Calcul : ~50 min/jour pour un joueur qui revient ; passif ~3 400 ; quêtes groupe, checkpoint et kills ~25 000 si faites ; playtime, daily, spin, pub ~9 000. Tout n'est pas fait chaque jour.

## 1. Argent qui entre par jour
| Source | R$/jour |
|---|---|
| Achats (39 795 × 0,60 % × 45,9) | 10 960 |
| Creator Rewards | 2 625 (≈ 4 000 récemment) |
| Pubs (12 000 à 20 000 vues) | ❓ voir §4 |
| **Total sûr** | **≈ 13 600** |

## 2. Combien d'UGC sortent gratuitement (modèle)
| E (points/jour d'un joueur fidèle) | UGC gratuites/jour | Coût/jour | % du revenu |
|---|---|---|---|
| 20 000 | 48 | 4 760 R$ | 35 % |
| **30 000 (estimation)** | **82** | **8 200 R$** | **60 %** |
| 40 000 | 119 | 11 940 R$ | 88 % |

Il faut y ajouter les UGC prises avec des points **achetés** : environ 16 par jour, 1 600 R$. Ces UGC sont déjà payées par leur pack, qui rapporte au moins 175 R$ par million de points.

👉 **Au total, à E = 30 000 :** environ **98 UGC/jour**, soit **≈ 9 800 R$/jour = 72 % du revenu**.
- Ta marge est d'environ **28 %**, juste sous ton objectif de 30 %. Tu n'es **pas perdant**, mais **à la limite**.
- Si les joueurs fidèles farment plus (E = 40 000), la marge tombe à ~0 %.

Le modèle montre aussi que seulement **~11 % de tous les points créés finissent en UGC**. Les autres appartiennent à des joueurs qui partent avant 2M.

## 3. Effet du prix d'une UGC normale (à E = 30 000)
| Prix | UGC gratuites/jour | Coût total/jour (avec les payées) | Marge |
|---|---|---|---|
| 2M (actuel) | 82 | ~9 800 R$ | **~28 %** ⚠️ |
| **2,5M** | 55 | ~7 000 R$ | **~48 %** ✅ |
| 3M | 48 | ~6 300 R$ | ~53 % ✅ |

**2,5M est le meilleur compromis :** il fait presque tout le gain de 3M, tout en restant atteignable pour les fidèles.
- Il faut ~5 semaines au lieu de ~4 à 30 000/jour.
- 3M rallonge l'attente sans gagner beaucoup plus.

## 4. Les pubs
- Il y a 0,3–0,5 pub par joueur, soit 12 000–20 000 pubs/jour, qui créent **12–20M points/jour**.
- Comme ~11 % seulement des points finissent en UGC, **une pub te coûte ~0,006 R$** (normales à 2M).
- 👉 Les pubs sont rentables dès **~6 R$ gagnés pour 1 000 vues**. C'est très bas : **garde la récompense à 1 000 points**.

## 5. Tes stats comparées aux autres jeux
| Stat | Toi | Position |
|---|---|---|
| Temps de jeu | 25,4 min | ✅ 84e |
| Rétention J1 / J7 | 10,9 % / 1,36 % | ✅ 84e |
| Rétention J30 | 0,40 % | ✅ au-dessus de la moyenne |
| Joueurs fidèles (DAU/MAU) | 5,1 % (~783 000 joueurs/mois) | ⚠️ bas : beaucoup ne jouent qu'une fois |
| Taux de payeurs | 0,60 % | ✅ 72e |
| **Dépense par payeur** | **45,9 R$** | ⚠️ **55e, ton point faible** |

## 6. Ce qui est bien ✅
- Les packs de points et les boosts sont très rentables.
- Les pubs sont rentables, même à 1 000 points.
- La rétention et le temps de jeu sont dans le top 16 %, ce qui fait monter les Creator Rewards.
- Le taux de payeurs est bon.
- Tu n'es **pas en perte** aujourd'hui.

## 7. Ce qui est mal ⚠️
1. **Marge ~28 % seulement**, et très sensible : si les fidèles farment un peu plus, tu tombes à 0.
2. **L'emissive à 6M** coûte 5× une normale pour seulement 3× les points.
3. **L'AFK n'a pas de limite.** C'est un petit effet sur la moyenne, mais une perte sur les gros joueurs AFK avec tous les pass.
4. **La dépense par payeur est moyenne** : il manque des offres chères.

## 8. Ce que tu dois faire (dans l'ordre)
1. **UGC normale : 2M → 2,5M points.** La marge passe d'environ 28 % à environ 48 %.
2. **Emissive : 6M → 15M points.** Il n'y en a que 70 : c'est le prix logique pour leur coût.
3. **Vérifie dans ECONOMY STATS** le nombre d'UGC qui sortent chaque jour.
   - Le modèle prévoit ~98/jour à 2M et ~70/jour à 2,5M.
   - Si tu vois beaucoup plus, E est plus haut que prévu : passe à 3M.
4. **Limite l'AFK** : gain passif ÷ 4 après 8 h dans la journée. Ça protège contre les gros joueurs AFK.
5. **Monte la dépense par payeur** : starter pack ~199 R$ (achat unique) et gros pack 10M points à 1 999 R$.
6. **Garde** les prix des pass, des packs et des boosts, et **1 000 points par pub**.

## Hypothèses
- Roblox reverse 70 % des achats, et les 45,9 R$ sont déjà nets.
- Un joueur fidèle joue 6 jours sur 10.
- Après 30 jours, la rétention garde la même pente (prudent).
- Environ la moitié des achats sont des packs de points.
- Stock à 100 R$ par copie normale et 500 R$ par emissive.
