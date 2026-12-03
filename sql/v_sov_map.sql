-- WH_Roma : la carte des expositions souveraines, une ligne par pays
CREATE OR ALTER VIEW dbo.v_sov_map AS
WITH s AS (
    SELECT REF_AREA AS c, TIME_PERIOD AS p,
           SUM(CASE WHEN BS_ITEM = 'A30' AND COUNT_AREA = 'U6' AND BS_COUNT_SECTOR = '2100'
                    THEN TRY_CAST(OBS_VALUE AS FLOAT) END) AS dom,   -- dette de son propre État
           SUM(CASE WHEN BS_ITEM = 'A30' AND COUNT_AREA = 'U2' AND BS_COUNT_SECTOR = '2100'
                    THEN TRY_CAST(OBS_VALUE AS FLOAT) END) AS ea,    -- dette de tous les États de la zone euro
           SUM(CASE WHEN BS_ITEM = 'T00' AND COUNT_AREA = 'Z5' AND BS_COUNT_SECTOR = '0000'
                    THEN TRY_CAST(OBS_VALUE AS FLOAT) END) AS ta     -- total du bilan
    FROM LH_Roma.dbo.bsi_sov
    GROUP BY REF_AREA, TIME_PERIOD
),
h AS (
    SELECT c, p, dom, ea, ta, 100.0 * dom / ea AS hb, 100.0 * dom / ta AS sa
    FROM s WHERE dom > 0 AND ea > 0 AND ta > 0
),
r AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY c ORDER BY hb DESC, p) AS rn_peak,
              ROW_NUMBER() OVER (PARTITION BY c ORDER BY p DESC) AS rn_last
    FROM h
)
SELECT l.c AS country, l.p AS as_of,
       l.dom AS dom_m, l.ea AS ea_m,
       CAST(ROUND(l.dom / 1000, 1) AS DECIMAL(9,1)) AS domestic_bn,
       CAST(ROUND((l.ea - l.dom) / 1000, 1) AS DECIMAL(9,1)) AS other_ea_bn,
       CAST(ROUND(l.hb, 1) AS DECIMAL(5,1)) AS home_bias,
       CAST(ROUND(l.sa, 2) AS DECIMAL(5,2)) AS sov_share_assets,
       CAST(ROUND(k.hb, 1) AS DECIMAL(5,1)) AS peak_home_bias,
       k.p AS peak_date
FROM r AS l
JOIN r AS k ON k.c = l.c AND k.rn_peak = 1
WHERE l.rn_last = 1;
