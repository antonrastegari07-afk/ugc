# Analyse de rentabilité — v2 (x2 et VIP corrigés à 499 R$)

> v2 : les boutons x2 et VIP affichent 399 dans le fichier du jeu, mais ce n'est qu'un texte de secours. LivePrices le remplace en jeu par le vrai prix Roblox : **499 R$**. Tous les calculs utilisent maintenant 499.

Aucun script n'est modifié. C'est seulement un calcul.

## 1. Les chiffres de base

**Ce que tu touches :** Roblox te donne 70 % de chaque achat.
Exemple : un achat à 499 R$ te rapporte 349 R$.

**Ce que coûtent les UGC (stock créé d'avance) :**

| UGC | Prix en points | Stock | Coût par copie | Coût pour 1 million de points dépensés |
|---|---|---|---|---|
| Normale (108 modèles) | 2 000 000 | 4 970 | 100 R$ | **50 R$** |
| Emissive (7 modèles) | 6 000 000 | 70 | 500 R$ | **83 R$** |

Le stock total coûte **532 000 R$** (497 000 + 35 000).
Pour tout vider, les joueurs doivent dépenser **10,36 milliards de points**.

> ⚠️ **Problème n°1 :** l'emissive coûte **5 fois** plus cher qu'une normale. Pourtant, elle n'est vendue que **3 fois** plus cher en points. 1 point dépensé sur une emissive te coûte 67 % de plus.

## 2. Ce que rapporte chaque produit (prix affichés dans le jeu)

Le chiffre important est ce que tu touches pour chaque million de points que tu donnes au joueur. Il faut que ce soit plus que le coût : 50 R$ (normale) ou 83 R$ (emissive). Avec une marge de 30 %, il faut 65 R$ (normale) ou 108 R$ (emissive).

| Produit (prix jeu) | Points donnés | Tu touches par million de points | Rentable ? |
|---|---|---|---|
| 2 500 pts — 4 R$ | 2 500 | 1 120 R$ | ✅ énorme marge |
| 100k — 29 R$ | 100 000 | 203 R$ | ✅ |
| 500k — 149 R$ | 500 000 | 209 R$ | ✅ |
| 2M — 499 R$ | 2 000 000 | 175 R$ | ✅ (le moins bon pack, mais OK) |
| Boost x2 30 min — 5 R$ | +1 800 | 1 944 R$ | ✅ |
| Boost x5 30 min — 9 R$ | +7 200 | 875 R$ | ✅ |
| Boost x10 30 min — 15 R$ | +16 200 | 648 R$ | ✅ |
| Boost x25 30 min — 29 R$ | +43 200 | 470 R$ | ✅ |

**Les packs et les boosts sont bien réglés.** Un joueur qui paie tous ses points ne te fait jamais perdre :
- marge de 71 % minimum sur une normale ;
- marge de 52 % minimum sur une emissive.

## 3. Les pass permanents (le vrai risque)

Les pass s'additionnent : x2 = 2, VIP = 2, x5 = 5, x10 = 10.
Un joueur avec tout a donc **19 points/seconde**, pour toujours. Il n'existe aucune limite d'AFK et le reload AFK garde le joueur connecté.

Le tableau montre après combien de jours le pass ne te rapporte plus rien. On suppose des points dépensés en UGC normales, avec une marge de 30 %.

| Pass (prix jeu) | Tu touches | Gain en plus | Perte si AFK 24h/24 après… | Perte si 8h/jour après… |
|---|---|---|---|---|
| x2 seul — 499 | 349 R$ | +1 pt/s | 57 jours | 170 jours |
| x2 ou VIP en plus d'un autre pass — 499 | 349 R$ | +2 pt/s | **28 jours** | 85 jours |
| x5 — 3 999 | 2 799 R$ | +5 pt/s | 91 jours | 272 jours |
| x10 — 7 999 | 5 599 R$ | +10 pt/s | 91 jours | 272 jours |

Si les points vont dans des emissives, ces durées sont presque divisées par 2 (par exemple 17 jours au lieu de 28).

**La « baleine » qui achète tout :**
- elle paie 12 996 R$, donc tu touches **9 097 R$** ;
- en AFK 24h/24 pendant 6 mois, elle gagne environ 295 millions de points, assez pour **prendre tout le catalogue** (108 normales + 7 emissives) ;
- le catalogue te coûte **14 300 R$**, donc tu **perds environ 5 200 R$** sur ce joueur ;
- à 8h par jour, elle prend environ 49 UGC (4 900 R$), donc tu restes **gagnant**.

**Les abonnements 30 jours** (le pire cas, AFK 24h/24 tout le mois) :

| Abonnement | Tu touches | Coût max en UGC normales | Coût max en emissives |
|---|---|---|---|
| x5 — 1 599 | 1 119 R$ | 648 R$ ✅ | 1 080 R$ ⚠️ (marge 3 %) |
| x10 — 3 199 | 2 239 R$ | 1 296 R$ ✅ | 2 160 R$ ⚠️ (marge 3 %) |

## 4. Les points gratuits (tout compté)

Voici tout ce qu'un joueur peut gagner gratuitement **par jour** :

| Source | Points/jour (max) |
|---|---|
| Temps passé (1 pt/s, sans limite) | 86 400 (103 680 avec groupe + premium) |
| Quêtes : rebirth 20k, groupe 10k, checkpoint 10k, kills 5k, sans mort 5k | 50 000 |
| Checkpoints (100 pts × 123, 3 runs) | ~36 900 |
| Kills (100 pts, 100 par jour, 150 pour les VIP) | 10 000 (15 000) |
| Récompenses de temps de jeu | 5 500 |
| Pubs (+1 000 chacune, limite 100 000/jour) | ~5 000 en pratique |
| Daily spin (valeur moyenne) | ~3 400 |
| Connexion journalière + série de jours | ~1 900 |
| **Total « farm gratuit complet »** | **~216 000** |

Il faut ajouter des gains uniques : codes (10k–30k), quête Discord 10k, parrainage 3 000 par invité, feedback 1k.

**Temps pour avoir une UGC (aux prix actuels) :**

| Profil | Points/jour | UGC normale (2M) | Emissive (6M) |
|---|---|---|---|
| Joueur normal, 1h/jour + quêtes | ~40 000 | 49 jours | 148 jours |
| AFK seul 24h/24, gratuit | 86 400 | 23 jours | 69 jours |
| AFK 24h/24 + groupe + premium | 103 680 | 19 jours | 58 jours |
| **Farm gratuit complet** | ~216 000 | **9 jours** | **28 jours** |
| Pass x2 (499 R$) + AFK + quêtes | ~303 000 | 7 jours | 20 jours |
| Tous les pass + AFK + quêtes | ~1 770 000 | 1,1 jour | 3,4 jours |

## 5. La règle qui décide si tu gagnes ou perds

Comme tes packs rapportent au moins 175 R$ par million, tu es rentable (avec 30 % de marge) **si la part des points payés en Robux, dans les points dépensés en UGC, est au moins de :**

- **37 %** pour les UGC normales (29 % sans marge) ;
- **62 %** pour les emissives (48 % sans marge).

👉 Ce chiffre existe déjà dans ton **admin panel → ECONOMY STATS** : c'est la part « payée en Robux » de chaque UGC sortie. Regarde-le :
- normales au-dessus de 37 % et emissives au-dessus de 62 % : **tu gagnes** ;
- en dessous : **tu perds**, et il faut appliquer les changements ci-dessous.

Dans un jeu Roblox, il est fréquent que moins de 5 % des joueurs paient. Avec une UGC normale gratuite en 9 jours de farm, il est donc probable que la part payée soit **sous** les 37 %.

## 6. Les points que les joueurs ont déjà

Les soldes sont dans le DataStore, donc impossibles à lire depuis le fichier du jeu. Aucun script ne fait la somme de tous les soldes.

La formule à appliquer est :
**dette = total des points de tous les joueurs ÷ 1 000 000 × 50 R$**
(ou × 83 R$ si les points finissent en emissives).

Exemple : 300 millions de points en circulation, c'est jusqu'à **15 000 R$** de stock UGC que tu dois déjà « payer » sans rentrée d'argent.

Si tu montes le prix d'une normale à 3M, cette dette baisse d'un tiers. Je peux ajouter un compteur « total des points en circulation » dans l'admin panel si tu veux le chiffre exact.

## 7. Prix conseillés (marge 30 %)

**A. Le plus important — prix des UGC en points :**

| | Actuel | Conseillé |
|---|---|---|
| UGC normale | 2 000 000 | **3 000 000** |
| UGC emissive | 6 000 000 | **15 000 000** (5 fois une normale, comme le coût) |

Avec ces prix, les seuils deviennent :
- **25 %** de points payés pour les normales (au lieu de 37 %) ;
- **25 %** pour les emissives (au lieu de 62 %).

Le farm gratuit complet passerait à 14 jours pour une normale et 69 jours pour une emissive. C'est logique : il n'y a que 70 emissives.

**B. Limiter l'AFK (le seul moyen de rendre les pass « à vie » sûrs) :**
- exemple : après **8 h** de jeu dans la journée, le gain passif est divisé par 4 jusqu'à minuit ;
- les joueurs normaux (1–4 h/jour) ne voient aucune différence ;
- la baleine passe d'une perte de −5 200 R$ à un **gain** d'environ +4 200 R$ (avec les prix du point A).

**C. Prix des pass, en gardant B (et A conseillé) :**

| Produit | Actuel | Conseillé | Pourquoi |
|---|---|---|---|
| x2 permanent | 499 | 499 ✅ | OK avec A et B |
| VIP | 499 | 499 ✅ | OK avec A et B |
| x5 permanent | 3 999 | 3 999 ✅ | OK |
| x10 permanent | 7 999 | 7 999 ✅ | OK |
| Abo x5 30 jours | 1 599 | 1 599 ✅ | OK si emissive ≥ 10M |
| Abo x10 30 jours | 3 199 | 3 199 ✅ | OK si emissive ≥ 10M |
| Packs (4 / 29 / 149 / 499) | — | inchangés ✅ | très rentables |
| Boosts 30 min (5 / 9 / 15 / 29) | — | inchangés ✅ | très rentables |

**Sans les points A et B** (tu ne changes que les prix en Robux), il faudrait :
- x2 et VIP à au moins **799** ;
- emissive à au moins **10 000 000**.

Même comme ça, un joueur qui reste AFK 24h/24 pendant des mois finit toujours par te coûter plus qu'il n'a payé. Seule la limite d'AFK règle ça.

## 8. Résumé

- ✅ Packs de points et boosts : bien réglés, tu gagnes beaucoup à chaque vente.
- ⚠️ Emissive à 6M : trop bon marché (coûte 5×, vendue 3×).
- ⚠️ AFK sans limite + pass à vie : un gros joueur AFK peut te faire perdre de l'argent.
- ⚠️ Points gratuits : une normale en 9 jours de farm gratuit. Tu ne gagnes que si au moins 37 % des points dépensés en UGC viennent de Robux. Vérifie ce chiffre dans ECONOMY STATS.

Hypothèses :
- 70 % reversé par Roblox ;
- 1 copie de chaque UGC maximum par joueur ;
- les prix du jeu sont ceux des textes de la boutique (LivePrices les remplace par le prix Roblox réel s'il est différent) ;
- le spin gratuit est compté à sa valeur moyenne ;
- les événements temporaires (œufs, codes) ne sont pas comptés dans le farm quotidien.
