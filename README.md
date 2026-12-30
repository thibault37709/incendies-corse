# Incendies en Corse : peut-on repérer les futurs grands feux ?

Modèle d'alerte XGBoost qui estime, dès le départ d'un incendie, son risque de devenir un grand feu (10 ha et plus).

Projet final du bootcamp Data Analyst & IA de La Capsule (2026), réalisé en équipe de 4. Ce dépôt contient mon travail sur le modèle et une sélection de mes requêtes SQL.

**[Voir la présentation complète du projet](https://quaint-moose-a7e.notion.site/Incendies-en-Corse-1973-2025-Peut-on-identifier-les-futurs-grands-feux-4432b9bb930a8006b9bfc175c186da70)** (contexte, analyse météo, tableau de bord Power BI)

## Résultat clé

En signalant les 10 % de feux jugés les plus à risque, le modèle repère **42 grands feux sur 167**, contre environ 17 en choisissant au hasard, soit **2,5 fois mieux**.

Environ 9 alertes sur 10 restent fausses : c'est un outil pour prioriser les moyens, pas une prédiction fiable.

## Données

Une ligne par feu, avec des données issues de quatre sources publiques :

| Source | Contenu |
|---|---|
| BDiff | Incendies |
| Météo France | Température, vent, humidité, précipitations |
| INSEE | Population et densité des communes |
| CORINE Land Cover | Occupation des sols |

Le fichier `incendie_ml.csv`, extrait de BigQuery, n'est pas inclus dans ce dépôt.

## Démarche

1. **Découpage temporel** : entraînement sur les feux de 1990 à 2015, test sur ceux de 2016 à 2025 (3 454 feux, dont 167 grands feux).
2. **Comparaison de groupes de variables**, de la règle de terrain 30×30×30 à un modèle complet (météo et contexte du feu).
3. **Réglage des hyperparamètres** en validation temporelle, par GridSearch puis RandomSearch.
4. **Choix du modèle le plus simple** à performance égale : 10 variables au lieu de 25.

## Comparaison des modèles

Résultats sur la période de test, avec 10 % des feux signalés :

| Modèle | Variables | Grands feux repérés (sur 167) | Précision | PR-AUC |
|---|---|---|---|---|
| Hasard | – | 17 | 4,8 % | 0,048 |
| Règle 30×30×30 | 4 | 27 | 7,8 % | 0,061 |
| Mêmes mesures, valeurs brutes | 3 | 36 | 10,4 % | 0,088 |
| + météo du jour | 9 | 39 | 11,3 % | 0,094 |
| + pluies cumulées | 12 | 38 | 11,0 % | 0,093 |
| + contexte du feu | 25 | 42 | 12,2 % | 0,111 |
| **Modèle retenu** | **10** | **42** | **12,2 %** | **0,110** |

## Limites

- 125 grands feux sur 167 ne sont pas signalés au seuil de 10 %. À 20 %, le modèle en repère 85, mais les fausses alertes passent de 303 à 606.
- La météo utilisée est celle de la journée, pas celle de l'heure du départ de feu.
- L'occupation des sols est connue à l'échelle de la commune, pas du point de départ.

## Contenu du dépôt

- `modele_grands_feux_xgboost.ipynb` : le notebook complet, avec le code, les résultats et les graphiques
- [`tableau_de_bord_incendies_corse.pdf`](tableau_de_bord_incendies_corse.pdf) : le tableau de bord Power BI de l'équipe (8 pages), dont j'ai réalisé les pages sur la météo et sur le machine learning
- `sql/` : des requêtes d'analyse écrites pour BigQuery

| Requête | Question posée |
|---|---|
| [`01_communes_incendies_repetes.sql`](sql/01_communes_incendies_repetes.sql) | Quelles communes sont touchées plusieurs fois la même année ? |
| [`02_meteo_par_taille_incendie.sql`](sql/02_meteo_par_taille_incendie.sql) | Les grands feux éclatent-ils dans des conditions météo différentes ? |
| [`03_pluie_30_jours_avant_incendie.sql`](sql/03_pluie_30_jours_avant_incendie.sql) | A-t-il moins plu avant les jours d'incendie qu'avant les autres jours ? |

Les tables interrogées sont dans le projet BigQuery de l'équipe : les requêtes se lisent, mais ne peuvent pas être relancées telles quelles.

## Outils

Python (Pandas, NumPy, Scikit-learn, XGBoost, Matplotlib) · SQL (BigQuery)

## Auteur

Thibault Morlain · [LinkedIn](https://www.linkedin.com/in/thibault-morlain-3a29b5166/) · [Portfolio](https://quaint-moose-a7e.notion.site/Thibault-Morlain-Data-Analyst-Portfolio-4432b9bb930a805ab77cf964a55dd56d)
