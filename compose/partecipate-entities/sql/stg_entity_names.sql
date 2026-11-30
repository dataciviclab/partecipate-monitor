-- stg_entity_names — nomi MEF distinti per cf/anno, normalizzati
--
-- internal: true. Una sola definizione della normalizzazione, letta da
-- mart_entity_names (intervalli) e mart_entity_links (confronto nomi).
-- La normalizzazione toglie punteggiatura e forme giuridiche, per non
-- contare come varianti "ACME S.P.A." e "ACME SPA".

WITH base AS (
    SELECT DISTINCT
        TRIM(REPLACE(REPLACE(partecipata_codice_fiscale, '[', ''), ']', '')) AS cf,
        anno,
        NULLIF(TRIM(partecipata_denominazione), '') AS denominazione
    FROM read_parquet('{support.mef_partecipazioni.clean}')
    WHERE NULLIF(TRIM(partecipata_codice_fiscale), '') IS NOT NULL
      AND NULLIF(TRIM(partecipata_denominazione), '') IS NOT NULL
)

SELECT
    cf,
    anno,
    denominazione,
    TRIM(REGEXP_REPLACE(
        REGEXP_REPLACE(
            REGEXP_REPLACE(UPPER(denominazione), '[^A-Z0-9 ]', ' ', 'g'),
            '\b(S P A|S R L|S C A R L|S C R L|S N C|S A S|SPA|SRL|SCARL|SCRL|SNC|SAS|'
            'SOCIETA|COOPERATIVA|COOP|CONSORZIO|FONDAZIONE|ISTITUZIONE|AZIENDA|ENTE|'
            'IN LIQUIDAZIONE)\b', ' ', 'g'
        ),
        '\s+', ' ', 'g'
    )) AS denominazione_normalizzata
FROM base
