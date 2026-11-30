-- mart_partecipate_entities — dimensione identità, 1 riga per CF società
--
-- Deriva dal clean MEF 2020-2023 via support locale (stesso repo).
-- La partecipazione resta l'unità di analisi: questa tabella dà un'identità
-- stabile al lato società. Contratto: docs/intelligence/ENTITY_MODEL.md.
--
-- Nota sullo stato di identificazione: il checksum dei CF a 11 cifre è
-- verificato dai test di build (0 errori al 2026-11-30), non ricalcolato qui.

WITH base AS (
    SELECT
        TRIM(REPLACE(REPLACE(partecipata_codice_fiscale, '[', ''), ']', '')) AS cf_societa,
        anno,
        NULLIF(TRIM(partecipata_denominazione), '') AS denominazione,
        NULLIF(TRIM(partecipata_forma_giuridica), '') AS forma_giuridica,
        NULLIF(TRIM(partecipata_stato_giuridico), '') AS stato_giuridico,
        NULLIF(TRIM(partecipata_regione_sede), '') AS regione_sede,
        NULLIF(TRIM(partecipata_divisione_ateco), '') AS divisione_ateco,
        TRIM(REPLACE(REPLACE(amministrazione_codice_fiscale, '[', ''), ']', '')) AS cf_ente,
        NULLIF(TRIM(tipo_controllo), '') AS tipo_controllo
    FROM read_parquet([
        '{support.mef_2020.path}', '{support.mef_2021.path}',
        '{support.mef_2022.path}', '{support.mef_2023.path}'
    ])
    WHERE NULLIF(TRIM(partecipata_codice_fiscale), '') IS NOT NULL
),

enti AS (
    SELECT cf_societa, anno, COUNT(DISTINCT cf_ente) AS n_enti
    FROM base
    GROUP BY cf_societa, anno
),

ultimo AS (
    SELECT
        cf_societa,
        ARG_MAX(denominazione, anno) AS denominazione_corrente,
        ARG_MAX(forma_giuridica, anno) AS forma_giuridica_corrente,
        ARG_MAX(stato_giuridico, anno) AS stato_giuridico_corrente,
        ARG_MAX(regione_sede, anno) AS regione_sede_corrente,
        ARG_MAX(divisione_ateco, anno) AS divisione_ateco_corrente,
        ARG_MAX(tipo_controllo, anno) AS tipo_controllo_ultimo,
        MIN(anno) AS anno_prima_osservazione,
        MAX(anno) AS anno_ultima_osservazione,
        COUNT(DISTINCT anno) AS n_anni_osservati,
        COUNT(DISTINCT denominazione) AS n_denominazioni
    FROM base
    GROUP BY cf_societa
),

enti_max AS (
    SELECT cf_societa, MAX(n_enti) AS n_enti_partecipanti_max
    FROM enti
    GROUP BY cf_societa
)

SELECT
    u.cf_societa,
    u.denominazione_corrente,
    u.forma_giuridica_corrente,
    u.stato_giuridico_corrente,
    u.anno_prima_osservazione,
    u.anno_ultima_osservazione,
    u.n_anni_osservati,
    u.n_denominazioni,
    e.n_enti_partecipanti_max,
    COALESCE(u.tipo_controllo_ultimo IS NOT NULL AND u.tipo_controllo_ultimo <> 'nessuno', false)
        AS controllo_pubblico_ultimo,
    u.regione_sede_corrente,
    u.divisione_ateco_corrente,
    CASE
        WHEN u.cf_societa IN (
            '0000000000000000', '000000000000EEEE',
            '02438750586XXXXX', '02438750586YYYYY',
            '0123456789000000', '1234567891023456'
        ) THEN 'segnaposto'
        WHEN LENGTH(u.cf_societa) = 11 AND REGEXP_MATCHES(u.cf_societa, '^[0-9]+$') THEN 'verificato'
        WHEN LENGTH(u.cf_societa) = 11 THEN 'non_standard'
        ELSE 'non_verificato'
    END AS stato_identificazione,
    'mef_partecipazioni' AS fonte,
    2026 AS anno_rilevazione
FROM ultimo u
JOIN enti_max e USING (cf_societa)
ORDER BY u.cf_societa
