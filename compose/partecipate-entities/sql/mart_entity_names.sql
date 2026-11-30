-- mart_entity_names — varianti di denominazione per CF, con intervallo di anni
--
-- Una riga per (cf_societa, denominazione, periodo contiguo). Se un nome
-- scompare e riappare, sono due righe distinte (tecnica gaps-and-islands).
-- `anno_a` è NULL quando la forma è ancora in uso all'ultima osservazione.
-- Contratto: docs/intelligence/ENTITY_MODEL.md.

WITH base AS (
    SELECT DISTINCT
        TRIM(REPLACE(REPLACE(partecipata_codice_fiscale, '[', ''), ']', '')) AS cf_societa,
        anno,
        NULLIF(TRIM(partecipata_denominazione), '') AS denominazione
    FROM read_parquet([
        '{support.mef_2020.path}', '{support.mef_2021.path}',
        '{support.mef_2022.path}', '{support.mef_2023.path}'
    ])
    WHERE NULLIF(TRIM(partecipata_codice_fiscale), '') IS NOT NULL
      AND NULLIF(TRIM(partecipata_denominazione), '') IS NOT NULL
),

islands AS (
    SELECT
        cf_societa,
        denominazione,
        anno,
        anno - ROW_NUMBER() OVER (
            PARTITION BY cf_societa, denominazione ORDER BY anno
        ) AS grp
    FROM base
),

ranges AS (
    SELECT
        cf_societa,
        denominazione,
        MIN(anno) AS anno_da,
        MAX(anno) AS anno_a
    FROM islands
    GROUP BY cf_societa, denominazione, grp
),

ultimo AS (
    SELECT cf_societa, MAX(anno) AS ultimo_anno
    FROM base
    GROUP BY cf_societa
)

SELECT
    r.cf_societa,
    r.denominazione,
    TRIM(REGEXP_REPLACE(
        REGEXP_REPLACE(
            REGEXP_REPLACE(UPPER(r.denominazione), '[^A-Z0-9 ]', ' ', 'g'),
            '\b(S P A|S R L|S C A R L|S C R L|S N C|S A S|SPA|SRL|SCARL|SCRL|SNC|SAS|'
            'SOCIETA|COOPERATIVA|COOP|CONSORZIO|FONDAZIONE|ISTITUZIONE|AZIENDA|ENTE|'
            'IN LIQUIDAZIONE)\b', ' ', 'g'
        ),
        '\s+', ' ', 'g'
    )) AS denominazione_normalizzata,
    r.anno_da,
    CASE WHEN r.anno_a = u.ultimo_anno THEN NULL ELSE r.anno_a END AS anno_a,
    'mef' AS fonte,
    'osservata_nel_tempo' AS tipo_variante,
    'osservata' AS stato
FROM ranges r
JOIN ultimo u USING (cf_societa)
ORDER BY r.cf_societa, r.anno_da
