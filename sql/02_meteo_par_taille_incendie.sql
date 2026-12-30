-- Météo moyenne selon la taille de l'incendie
--
-- Question : les grands feux éclatent-ils dans des conditions différentes ?
-- Méthode  : associer à chaque incendie la météo du jour dans sa commune et la pluie
--            des 30 relevés quotidiens précédents (fonction de fenêtrage), puis
--            calculer les moyennes par catégorie de taille.
-- Résultat : une vue avec une ligne par catégorie, de la plus petite à la plus grande.

CREATE OR REPLACE VIEW `la-capsule-projet-final.incendies_corse.vue_meteo_par_taille_incendie` AS
WITH meteo AS (
  SELECT
    id_meteo,
    temperature_max_c,
    vent_max_horaire_ms,
    humidite_min_pct,
    SUM(precipitations_mm) OVER (
      PARTITION BY code_insee ORDER BY date
      ROWS BETWEEN 30 PRECEDING AND 1 PRECEDING
    ) AS pluie_30j_mm
  FROM `la-capsule-projet-final.dbt_projet_final_marts.dim_meteo`
)
SELECT
  f.taille_incendie,
  MIN(f.surface_parcourue_ha) AS surface_min_ha,
  COUNT(*) AS nb_incendies,
  ROUND(AVG(m.temperature_max_c), 1) AS temperature_max_moy,
  ROUND(AVG(m.vent_max_horaire_ms), 1) AS vent_max_moy,
  ROUND(AVG(m.humidite_min_pct), 1) AS humidite_min_moy,
  ROUND(AVG(m.pluie_30j_mm), 1) AS pluie_30j_moy
FROM `la-capsule-projet-final.dbt_projet_final_marts.fait_incendies` AS f
JOIN meteo AS m ON m.id_meteo = f.id_meteo
GROUP BY f.taille_incendie
ORDER BY surface_min_ha;
