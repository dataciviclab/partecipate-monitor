-- mart_entity_links — corrispondenze CF società → fonte esterna
--
-- Una riga per (cf_societa, fonte_esterna). Non è un flag globale "match":
-- ogni collegamento ha fonte, anno, provenienza e stato.
--
-- stato_match:
--   ambiguo       la fonte associa più nomi allo stesso CF
--   coerente      nome normalizzato uguale o contenuto nell'altro
--   da_verificare nessuna delle precedenti (alias, rinomina o errore della fonte)
-- `verificato` non è prodotto qui: richiede una verifica manuale registrata.
--
-- Legge mart_partecipate_entities (stessa sessione MART, ordine in dataset.yml).

WITH ent AS (
    SELECT
        cf_societa,
        denominazione_corrente,
        TRIM(REGEXP_REPLACE(
            REGEXP_REPLACE(
                REGEXP_REPLACE(UPPER(denominazione_corrente), '[^A-Z0-9 ]', ' ', 'g'),
                '\b(S P A|S R L|S C A R L|S C R L|S N C|S A S|SPA|SRL|SCARL|SCRL|SNC|SAS|'
                'SOCIETA|COOPERATIVA|COOP|CONSORZIO|FONDAZIONE|ISTITUZIONE|AZIENDA|ENTE|'
                'IN LIQUIDAZIONE)\b', ' ', 'g'
            ),
            '\s+', ' ', 'g'
        )) AS nome_norm
    FROM mart_partecipate_entities
),

joined AS (
    SELECT
        l.*,
        e.cf_societa,
        e.nome_norm,
        TRIM(REGEXP_REPLACE(
            REGEXP_REPLACE(
                REGEXP_REPLACE(UPPER(l.nome_fonte), '[^A-Z0-9 ]', ' ', 'g'),
                '\b(S P A|S R L|S C A R L|S C R L|S N C|S A S|SPA|SRL|SCARL|SCRL|SNC|SAS|'
                'SOCIETA|COOPERATIVA|COOP|CONSORZIO|FONDAZIONE|ISTITUZIONE|AZIENDA|ENTE|'
                'IN LIQUIDAZIONE)\b', ' ', 'g'
            ),
            '\s+', ' ', 'g'
        )) AS fonte_norm
    FROM stg_entity_links l
    JOIN ent e ON e.cf_societa = l.chiave_esterna
),

classified AS (
    SELECT
        *,
        CASE
            WHEN n_nomi_fonte > 1 THEN 'ambiguo'
            WHEN nome_norm <> '' AND fonte_norm <> ''
             AND (nome_norm = fonte_norm
                  OR nome_norm LIKE '%' || fonte_norm || '%'
                  OR fonte_norm LIKE '%' || nome_norm || '%')
                THEN 'coerente'
            ELSE 'da_verificare'
        END AS stato_match
    FROM joined
)

SELECT
    cf_societa,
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
ORDER BY fonte_esterna, cf_societa
