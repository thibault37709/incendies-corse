-- Communes ayant connu plusieurs incendies la même année
--
-- Question : quelles communes sont touchées à répétition ?
-- Méthode  : compter les incendies par commune et par année, puis le nombre
--            d'années où une commune en a connu au moins deux.
-- Résultat : les 20 communes les plus concernées.

WITH par_commune_annee AS (
  SELECT
    f.code_insee,
    c.nom_commune,
    f.annee,
    COUNT(DISTINCT f.id_incendie) AS nb_incendies
  FROM `la-capsule-projet-final.dbt_projet_final_marts.fait_incendies` AS f
  LEFT JOIN `la-capsule-projet-final.dbt_projet_final_marts.dim_communes` AS c
    ON f.code_insee = c.code_insee
  GROUP BY f.code_insee, c.nom_commune, f.annee
)
SELECT
  code_insee,
  nom_commune,
  COUNTIF(nb_incendies >= 2) AS nb_annees_avec_plusieurs_incendies,
  COUNT(*) AS nb_annees_avec_au_moins_un_incendie,
  SUM(nb_incendies) AS total_incendies,
  MAX(nb_incendies) AS max_sur_une_annee
FROM par_commune_annee
GROUP BY code_insee, nom_commune
ORDER BY nb_annees_avec_plusieurs_incendies DESC, total_incendies DESC
LIMIT 20;
