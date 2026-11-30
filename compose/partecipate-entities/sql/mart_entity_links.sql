-- mart_entity_links — corrispondenze CF società → fonte esterna
--
-- Una riga per (cf, fonte_esterna, anno_fonte). Non è un flag globale "match":
-- ogni collegamento ha fonte, anno, provenienza e stato.
--
-- stato_match:
--   ambiguo       la fonte associa più nomi normalizzati allo stesso CF
--   coerente      nome normalizzato uguale o contenuto nell'altro
--   da_verificare nessuna delle precedenti (alias, rinomina o errore della fonte)
-- `verificato` non è prodotto qui: richiede una verifica manuale registrata.
--
-- Legge mart_partecipate_entities, stg_entity_names e stg_entity_links
-- (stessa sessione MART, ordine in dataset.yml).

WITH ent AS (
    SELECT
        e.cf,
        e.denominazione_corrente,
        n.denominazione_normalizzata AS ent_norm
    FROM mart_partecipate_entities e
    LEFT JOIN (
        SELECT DISTINCT cf, denominazione, denominazione_normalizzata
        FROM stg_entity_names
    ) n ON n.cf = e.cf AND n.denominazione = e.denominazione_corrente
),

joined AS (
    SELECT
        l.*,
        e.cf AS cf_ent,
        e.ent_norm
    FROM stg_entity_links l
    JOIN ent e ON e.cf = l.chiave_esterna
),

classified AS (
    SELECT
        *,
        CASE
            WHEN n_nomi_fonte > 1 THEN 'ambiguo'
            WHEN ent_norm <> '' AND nome_norm <> ''
             AND (ent_norm = nome_norm
                  OR ent_norm LIKE '%' || nome_norm || '%'
                  OR nome_norm LIKE '%' || ent_norm || '%')
                THEN 'coerente'
            ELSE 'da_verificare'
        END AS stato_match
    FROM joined
)

SELECT
    cf_ent AS cf,
    fonte_esterna,
    chiave_esterna,
    'fiscal_code' AS tipo_chiave,
    anno_fonte,
    CASE stato_match
        WHEN 'ambiguo' THEN 'cf_esatto_nome_ambiguo'
        WHEN 'coerente' THEN 'cf_esatto_nome_coerente'
        ELSE 'cf_esatto_nome_discorde'
    END AS metodo_match,
    stato_match,
    provenienza,
    ruolo AS note
FROM classified
ORDER BY fonte_esterna, cf
