-- Pluie cumulée avant un incendie : effet de la sécheresse
--
-- Question : a-t-il moins plu avant les jours d'incendie qu'avant les autres jours ?
-- Méthode  : cumuler la pluie des 30 relevés quotidiens précédents pour chaque commune,
--            puis comparer les jours avec et sans incendie, de juin à septembre.
-- Résultat : la pluie cumulée moyenne (en mm) pour chaque type de jour.

WITH pluie AS (
  SELECT code_insee, date, TX,
         SUM(RR) OVER (PARTITION BY code_insee ORDER BY date
                       ROWS BETWEEN 30 PRECEDING AND 1 PRECEDING) AS pluie_30j
  FROM `la-capsule-projet-final.incendies_corse.meteo_communes_1973_2025`
),
jours_feu AS (
  SELECT DISTINCT `Code INSEE` AS code_insee,
         DATE(`Date de première alerte`, 'Europe/Paris') AS date
  FROM `la-capsule-projet-final.incendies_corse.bdiff_raw`
  WHERE `Département` IN ('2A', '2B')
)
SELECT
  IF(f.code_insee IS NULL, 'jour sans incendie', 'jour avec incendie') AS type_jour,
  ROUND(AVG(p.pluie_30j), 1) AS pluie_30j_moyenne_mm
FROM pluie AS p
LEFT JOIN jours_feu AS f ON p.code_insee = f.code_insee AND p.date = f.date
WHERE EXTRACT(MONTH FROM p.date) BETWEEN 6 AND 9
GROUP BY 1;
