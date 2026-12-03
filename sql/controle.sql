-- WH_Roma : vérification après l'exécution
SELECT COUNT(*) AS lignes, COUNT(DISTINCT REF_AREA) AS pays, MIN(TIME_PERIOD) AS debut, MAX(TIME_PERIOD) AS fin
FROM LH_Roma.dbo.bsi_sov;

SELECT country, home_bias, domestic_bn, other_ea_bn, sov_share_assets, peak_home_bias, peak_date
FROM dbo.v_sov_map ORDER BY home_bias DESC;

SELECT CAST(ROUND(SUM(ea_m) / 1000, 0) AS INT) AS total_md_eur,
       CAST(ROUND(100 * SUM(dom_m) / SUM(ea_m), 1) AS DECIMAL(4,1)) AS part_nationale_pct
FROM dbo.v_sov_map;
