-- mart_entity_names — varianti di denominazione per CF, con intervallo di anni
--
-- Una riga per (cf, denominazione, periodo contiguo). Se un nome scompare e
-- riappare, sono due righe distinte (tecnica gaps-and-islands).
-- `anno_a` è NULL quando la forma è ancora in uso all'ultima osservazione.
-- Legge stg_entity_names (internal): la normalizzazione vive lì.
-- Contratto: docs/intelligence/ENTITY_MODEL.md.

WITH base AS (
    SELECT cf, anno, denominazione, denominazione_normalizzata
    FROM stg_entity_names
),

islands AS (
    SELECT
        cf,
        denominazione,
        denominazione_normalizzata,
        anno,
        anno - ROW_NUMBER() OVER (
            PARTITION BY cf, denominazione ORDER BY anno
        ) AS grp
    FROM base
),

ranges AS (
    SELECT
        cf,
        denominazione,
        MAX(denominazione_normalizzata) AS denominazione_normalizzata,
        MIN(anno) AS anno_da,
        MAX(anno) AS anno_a
    FROM islands
    GROUP BY cf, denominazione, grp
),

ultimo AS (
    SELECT cf, MAX(anno) AS ultimo_anno
    FROM base
    GROUP BY cf
)

SELECT
    r.cf,
    r.denominazione,
    r.denominazione_normalizzata,
    r.anno_da,
    CASE WHEN r.anno_a = u.ultimo_anno THEN NULL ELSE r.anno_a END AS anno_a,
    'mef' AS fonte,
    'osservata_nel_tempo' AS tipo_variante,
    'osservata' AS stato
FROM ranges r
JOIN ultimo u USING (cf)
ORDER BY r.cf, r.anno_da
