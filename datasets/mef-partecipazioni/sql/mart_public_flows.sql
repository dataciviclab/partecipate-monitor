-- mart_public_flows — flussi ente → società per natura, 2020–2023
--
-- 1 riga = 1 (cf_ente, cf_societa, anno, tipo_flusso). Multi-anno: richiede `years`.
-- Tre sole classi osservabili nella fonte. Contributi e ricapitalizzazioni non sono
-- distinguibili dal MEF: non vengono inventati.
-- Gli importi NON sono sommabili tra tipi né tra colonne.
-- Vedi docs/intelligence/MART_CONTRACTS.md.

WITH base AS (
    SELECT
        TRIM(REPLACE(REPLACE(amministrazione_codice_fiscale, '[', ''), ']', '')) AS cf_ente,
        TRIM(REPLACE(REPLACE(partecipata_codice_fiscale, '[', ''), ']', '')) AS cf_societa,
        anno,
        totale_oneri_importo_impegnato AS oneri_impegnati,
        totale_oneri_importo_pagato_c_residui AS oneri_pagati_residui,
        totale_oneri_importo_pagato_c_competenza AS oneri_pagati_competenza,
        CAST(
            COALESCE(importo_impegnato_servizio_1, 0) +
            COALESCE(importo_impegnato_servizio_2, 0) +
            COALESCE(importo_impegnato_servizio_3, 0) +
            COALESCE(importo_impegnato_servizio_4, 0) +
            COALESCE(importo_impegnato_servizio_5, 0)
        AS BIGINT) AS importo_servizio
    FROM clean_input
),

classificati AS (
    SELECT
        *,
        CASE
            WHEN oneri_impegnati > 0 AND importo_servizio > 0
                 AND oneri_impegnati = importo_servizio
                THEN 'corrispettivo_servizio'
            WHEN oneri_impegnati > 0
                THEN 'onere_non_classificato'
            WHEN oneri_impegnati IS NULL AND importo_servizio > 0
                THEN 'servizio_oneri_non_riportati'
        END AS tipo_flusso
    FROM base
)

SELECT
    cf_ente,
    cf_societa,
    anno,
    tipo_flusso,
    CASE WHEN tipo_flusso IN ('corrispettivo_servizio', 'onere_non_classificato')
         THEN oneri_impegnati END AS importo_impegnato,
    CASE WHEN tipo_flusso IN ('corrispettivo_servizio', 'onere_non_classificato')
         THEN oneri_pagati_residui END AS importo_pagato_residui,
    CASE WHEN tipo_flusso IN ('corrispettivo_servizio', 'onere_non_classificato')
         THEN oneri_pagati_competenza END AS importo_pagato_competenza,
    CASE WHEN importo_servizio > 0 THEN importo_servizio END AS importo_servizio,
    CASE tipo_flusso
        WHEN 'corrispettivo_servizio'
            THEN 'oneri > 0 e oneri = somma importi servizio'
        WHEN 'onere_non_classificato'
            THEN 'oneri > 0 e oneri diverso dalla somma importi servizio'
        ELSE 'oneri non riportati e importo servizio > 0'
    END AS regola_classificazione,
    CASE WHEN tipo_flusso = 'servizio_oneri_non_riportati'
         THEN 'not_reported' ELSE 'observed' END AS stato_oneri,
    'mef_partecipazioni' AS fonte,
    anno AS anno_rilevazione
FROM classificati
WHERE tipo_flusso IS NOT NULL
ORDER BY cf_ente, cf_societa, anno, tipo_flusso
