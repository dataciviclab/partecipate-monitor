-- mart_entity_panel — panel società × esercizio, 2020–2023
--
-- 1 riga = 1 (cf, anno). Multi-anno: richiede `years: [2020..2023]` in dataset.yml,
-- il runner espone l'unione dei clean come `clean_input`.
-- Nessun forward-fill: i flag usano solo anni effettivamente osservati.
-- Vedi docs/intelligence/MART_CONTRACTS.md.

WITH base AS (
    SELECT
        TRIM(REPLACE(REPLACE(partecipata_codice_fiscale, '[', ''), ']', '')) AS cf,
        anno,
        MAX(TRIM(partecipata_denominazione)) AS denominazione,
        MAX(partecipata_forma_giuridica) AS forma_giuridica,
        MAX(partecipata_stato_giuridico) AS stato_giuridico,
        MAX(partecipata_anno_di_costituzione) AS anno_costituzione,
        MAX(partecipata_divisione_ateco) AS divisione_ateco,
        MAX(partecipata_settore_attivita) AS settore_attivita,
        MAX(partecipata_regione_sede) AS regione_sede,
        MAX(partecipata_provincia_sede) AS provincia_sede,
        MAX(partecipata_comune_sede) AS comune_sede,
        MAX(partecipata_nazione) AS nazione,
        MAX(partecipata_tipo_contabilita) AS tipo_contabilita,
        MAX(partecipata_valore_della_produzione_co_e_p) AS valore_produzione,
        MAX(partecipata_costo_della_produzione_co_e_p) AS costo_produzione,
        MAX(partecipata_costo_del_personale_co_e_p) AS costo_personale,
        MAX(partecipata_risultato_d_esercizio_co_e_p) AS risultato_esercizio,
        MAX(partecipata_patrimonio_netto_co_e_p) AS patrimonio_netto,
        NULLIF(MAX(partecipata_numero_di_addetti), 0) AS addetti,
        MAX(partecipata_totale_entrate_co_f) AS entrate_finanziarie,
        MAX(partecipata_totale_uscite_co_f) AS uscite_finanziarie
    FROM clean_input
    GROUP BY 1, 2
),

stati AS (
    SELECT
        *,
        CASE
            WHEN tipo_contabilita = 'Contabilità finanziaria' THEN
                CASE WHEN entrate_finanziarie IS NOT NULL
                     THEN 'observed' ELSE 'not_reported' END
            WHEN tipo_contabilita IS NOT NULL THEN
                CASE WHEN valore_produzione IS NOT NULL OR patrimonio_netto IS NOT NULL
                     THEN 'observed' ELSE 'not_reported' END
            ELSE 'not_applicable'
        END AS stato_finanziario,
        CASE WHEN addetti IS NOT NULL THEN 'observed' ELSE 'not_reported' END AS stato_addetti
    FROM base
),

flags AS (
    SELECT
        *,
        COALESCE(stato_finanziario = 'observed' AND risultato_esercizio < 0, false) AS flag_perdita,
        COALESCE(stato_finanziario = 'observed' AND patrimonio_netto < 0, false) AS flag_pn_negativo,
        (stato_giuridico = 'In liquidazione volontaria o scioglimento') AS flag_liquidazione,
        (stato_giuridico = 'Soggetta a procedure concorsuali') AS flag_concorsuale,
        (stato_giuridico = 'Inattiva') AS flag_inattiva,
        (stato_giuridico = 'Sospesa') AS flag_sospesa,
        (stato_giuridico = 'Cessata') AS flag_cessata
    FROM stati
)

SELECT
    *,
    COUNT(risultato_esercizio) OVER w AS n_anni_osservati,
    (COUNT(risultato_esercizio) OVER w = 3
        AND MAX(risultato_esercizio) OVER w < 0
        AND MAX(anno) OVER w - MIN(anno) OVER w = 2) AS flag_perdita_3anni,
    'mef_partecipazioni' AS fonte,
    anno AS anno_rilevazione
FROM flags
WINDOW w AS (PARTITION BY cf ORDER BY anno ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
ORDER BY cf, anno
