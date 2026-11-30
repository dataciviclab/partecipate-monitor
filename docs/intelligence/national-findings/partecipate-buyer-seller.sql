-- partecipate-buyer-seller.sql — query riproducibili del finding
-- Fonti pubblicate al 2026-11-30. Eseguire con DuckDB (read-only).
-- Uso: duckdb < partecipate-buyer-seller.sql

CREATE VIEW ent AS
SELECT * FROM read_parquet(
  'https://storage.googleapis.com/dataciviclab-mart/partecipate-pubbliche/partecipate_entities/2026/mart_partecipate_entities.parquet'
);

CREATE VIEW lnk AS
SELECT * FROM read_parquet(
  'https://storage.googleapis.com/dataciviclab-mart/partecipate-pubbliche/partecipate_entities/2026/mart_entity_links.parquet'
);

CREATE VIEW flussi AS
SELECT * FROM read_parquet(
  'https://storage.googleapis.com/dataciviclab-mart/partecipate-pubbliche/mef_partecipazioni/mart_public_flows.parquet'
)
WHERE anno = 2023;

-- 0. Base
SELECT COUNT(DISTINCT cf) AS stazioni_appaltanti_2023
FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023;

SELECT SUM(importo_servizio) / 1e9 AS servizio_totale_mld
FROM flussi WHERE importo_servizio > 0;

-- 1. Intersezione ampia: SA 2023 con servizio MEF 2023
WITH sa AS (
  SELECT cf FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023
),
serv AS (
  SELECT cf_societa AS cf, SUM(importo_servizio) AS serv
  FROM flussi WHERE importo_servizio > 0 GROUP BY 1
)
SELECT COUNT(*) AS entita, ROUND(SUM(serv) / 1e9, 3) AS mld
FROM sa JOIN serv USING (cf);

-- 2. Stati di identità ANAC
WITH sa AS (
  SELECT cf FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023
),
serv AS (
  SELECT cf_societa AS cf, SUM(importo_servizio) AS serv
  FROM flussi WHERE importo_servizio > 0 GROUP BY 1
),
x AS (SELECT sa.cf, serv.serv FROM sa JOIN serv USING (cf))
SELECT COALESCE(l.stato_match, 'nessun link') AS stato,
       COUNT(*) AS entita,
       ROUND(SUM(x.serv) / 1e9, 3) AS mld
FROM x
LEFT JOIN lnk l
  ON l.cf = x.cf AND l.fonte_esterna = 'anac' AND l.anno_fonte = 2023
GROUP BY 1 ORDER BY 2 DESC;

-- 3. Sottoinsieme stretto: nome coerente in ANAC e BDAP
WITH sa AS (
  SELECT cf FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023
),
serv AS (
  SELECT cf_societa AS cf, SUM(importo_servizio) AS serv
  FROM flussi WHERE importo_servizio > 0 GROUP BY 1
),
x AS (SELECT sa.cf, serv.serv FROM sa JOIN serv USING (cf)),
a AS (SELECT cf, stato_match FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023),
b AS (SELECT cf, stato_match FROM lnk WHERE fonte_esterna = 'bdap')
SELECT COUNT(*) AS entita, ROUND(SUM(x.serv) / 1e9, 3) AS mld
FROM x
JOIN a ON a.cf = x.cf
JOIN b ON b.cf = x.cf
WHERE a.stato_match = 'coerente' AND b.stato_match = 'coerente';

-- 4. Perimetro per tipo di flusso
WITH sa AS (
  SELECT cf FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023
)
SELECT f.tipo_flusso, COUNT(*) AS relazioni, ROUND(SUM(f.importo_servizio) / 1e9, 3) AS mld
FROM flussi f JOIN sa ON f.cf_societa = sa.cf
WHERE f.importo_servizio > 0
GROUP BY 1 ORDER BY 3 DESC;

-- 5. Controllo pubblico
WITH sa AS (
  SELECT cf FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023
),
serv AS (
  SELECT cf_societa AS cf, SUM(importo_servizio) AS serv
  FROM flussi WHERE importo_servizio > 0 GROUP BY 1
)
SELECT e.controllo_pubblico_ultimo, COUNT(*) AS entita, ROUND(SUM(serv.serv) / 1e9, 3) AS mld
FROM sa JOIN serv USING (cf) JOIN ent e USING (cf)
GROUP BY 1;

-- 6. Primi 10 e concentrazione
WITH sa AS (
  SELECT cf FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023
),
serv AS (
  SELECT cf_societa AS cf, SUM(importo_servizio) AS serv
  FROM flussi WHERE importo_servizio > 0 GROUP BY 1
),
tot AS (SELECT SUM(serv.serv) AS tot FROM sa JOIN serv USING (cf)),
top AS (
  SELECT SUM(serv) AS t
  FROM (SELECT serv.serv FROM sa JOIN serv USING (cf) ORDER BY serv.serv DESC LIMIT 10)
)
SELECT ROUND(100.0 * top.t / tot.tot, 1) AS quota_primi_10
FROM tot, top;

WITH sa AS (
  SELECT cf FROM lnk WHERE fonte_esterna = 'anac' AND anno_fonte = 2023
),
serv AS (
  SELECT cf_societa AS cf, SUM(importo_servizio) AS serv
  FROM flussi WHERE importo_servizio > 0 GROUP BY 1
)
SELECT ent.denominazione_corrente, ROUND(serv.serv / 1e6, 1) AS servizio_mln,
       ent.regione_sede_corrente
FROM sa JOIN serv USING (cf) JOIN ent USING (cf)
ORDER BY serv.serv DESC LIMIT 10;
