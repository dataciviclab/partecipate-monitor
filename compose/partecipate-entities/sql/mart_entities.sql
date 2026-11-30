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
        TRIM(REPLACE(REPLACE(partecipata_codice_fiscale, '[', ''), ']', '')) AS cf,
        anno,
        NULLIF(TRIM(partecipata_denominazione), '') AS denominazione,
        NULLIF(TRIM(partecipata_forma_giuridica), '') AS forma_giuridica,
        NULLIF(TRIM(partecipata_stato_giuridico), '') AS stato_giuridico,
        NULLIF(TRIM(partecipata_regione_sede), '') AS regione_sede,
        NULLIF(TRIM(partecipata_divisione_ateco), '') AS divisione_ateco,
        TRIM(REPLACE(REPLACE(amministrazione_codice_fiscale, '[', ''), ']', '')) AS cf_ente,
        NULLIF(TRIM(tipo_controllo), '') AS tipo_controllo
    FROM read_parquet('{support.mef_partecipazioni.clean}')
    WHERE NULLIF(TRIM(partecipata_codice_fiscale), '') IS NOT NULL
),

enti AS (
    SELECT cf, anno, COUNT(DISTINCT cf_ente) AS n_enti
    FROM base
    GROUP BY cf, anno
),

ultimo_anno AS (
    SELECT cf, MAX(anno) AS anno_ultimo
    FROM base
    GROUP BY cf
),

ultimo AS (
    -- Solo l'ultimo anno. Gli attributi societari sono presi con MAX (una
    -- scelta deterministica se due enti scrivono forme diverse); il controllo
    -- è aggregato per ente, perché nello stesso anno enti diversi possono
    -- dichiarare cose diverse. Regola: "almeno un ente dichiara".
    SELECT
        b.cf,
        MAX(b.denominazione) AS denominazione_corrente,
        MAX(b.forma_giuridica) AS forma_giuridica_corrente,
        MAX(b.stato_giuridico) AS stato_giuridico_corrente,
        MAX(b.regione_sede) AS regione_sede_corrente,
        MAX(b.divisione_ateco) AS divisione_ateco_corrente,
        COUNT(b.tipo_controllo) > 0 AS controllo_dichiarato_ultimo,
        COUNT(*) FILTER (
            WHERE b.tipo_controllo IS NOT NULL AND b.tipo_controllo <> 'nessuno'
        ) > 0 AS controllo_pubblico_ultimo
    FROM base b
    JOIN ultimo_anno u ON u.cf = b.cf AND b.anno = u.anno_ultimo
    GROUP BY b.cf
),

storico AS (
    SELECT
        cf,
        MIN(anno) AS anno_prima_osservazione,
        MAX(anno) AS anno_ultima_osservazione,
        COUNT(DISTINCT anno) AS n_anni_osservati,
        COUNT(DISTINCT denominazione) AS n_denominazioni
    FROM base
    GROUP BY cf
),

enti_max AS (
    SELECT cf, MAX(n_enti) AS n_enti_partecipanti_max
    FROM enti
    GROUP BY cf
)

SELECT
    u.cf,
    u.denominazione_corrente,
    u.forma_giuridica_corrente,
    u.stato_giuridico_corrente,
    s.anno_prima_osservazione,
    s.anno_ultima_osservazione,
    s.n_anni_osservati,
    s.n_denominazioni,
    e.n_enti_partecipanti_max,
    u.controllo_pubblico_ultimo,
    u.controllo_dichiarato_ultimo,
    u.regione_sede_corrente,
    u.divisione_ateco_corrente,
    CASE
        WHEN u.cf IN (
            '0000000000000000', '000000000000EEEE',
            '02438750586XXXXX', '02438750586YYYYY',
            '0123456789000000', '1234567891023456'
        ) THEN 'segnaposto'
        WHEN LENGTH(u.cf) = 11 AND REGEXP_MATCHES(u.cf, '^[0-9]+$') THEN 'verificato'
        WHEN LENGTH(u.cf) = 11 THEN 'non_standard'
        ELSE 'non_verificato'
    END AS stato_identificazione,
    'mef_partecipazioni' AS fonte,
    2026 AS anno_rilevazione
FROM ultimo u
JOIN storico s USING (cf)
JOIN enti_max e USING (cf)
ORDER BY u.cf
