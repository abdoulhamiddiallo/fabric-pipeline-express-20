-- Script « Map exposures » sur WH_Roma : deux jeux de résultats
DECLARE @asof VARCHAR(7), @tot INT, @pct VARCHAR(10), @big VARCHAR(120), @drop VARCHAR(160);
SELECT @asof = MAX(as_of), @tot = CAST(ROUND(SUM(ea_m) / 1000, 0) AS INT),
       @pct = REPLACE(CAST(CAST(ROUND(100 * SUM(dom_m) / SUM(ea_m), 1) AS DECIMAL(4,1)) AS VARCHAR(10)), '.', ',')
FROM dbo.v_sov_map;
SELECT TOP 1 @big = CONCAT(country, ', ', REPLACE(CAST(domestic_bn AS VARCHAR(12)), '.', ','), ' Md€')
FROM dbo.v_sov_map ORDER BY domestic_bn DESC;
SELECT TOP 1 @drop = CONCAT(country, ', de ', REPLACE(CAST(peak_home_bias AS VARCHAR(8)), '.', ','), ' % en ', peak_date,
                            ' à ', REPLACE(CAST(home_bias AS VARCHAR(8)), '.', ','), ' %')
FROM dbo.v_sov_map ORDER BY peak_home_bias - home_bias DESC;

-- Jeu 1 : un pays par ligne, du plus « national » au plus diversifié (lu par le Filter)
SELECT country, home_bias, domestic_bn, other_ea_bn
FROM dbo.v_sov_map ORDER BY home_bias DESC;

-- Jeu 2 : la phrase du jour (lue par Teams)
SELECT CONCAT('Au ', @asof, ', les banques des 21 pays de la zone euro détiennent ', @tot,
              ' Md€ de dette publique de la zone euro, dont ', @pct, ' % émise par leur propre État. ',
              'Le plus gros portefeuille national : ', @big, '. La plus forte désintoxication : ', @drop, '.') AS msg;
