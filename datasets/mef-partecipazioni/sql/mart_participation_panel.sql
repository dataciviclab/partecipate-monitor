-- mart_participation_panel — relazione ente × società × anno, 2020–2023
--
-- 1 riga = 1 (cf_ente, cf_societa, anno). Multi-anno: richiede `years` in dataset.yml.
-- Il grano coincide con la primary key del clean (verificato: 0 duplicati).
-- Nessuna aggregazione per società: il roll-up è a carico del consumatore.
-- Vedi docs/intelligence/MART_CONTRACTS.md.

WITH base AS (
    SELECT
        TRIM(REPLACE(REPLACE(amministrazione_codice_fiscale, '[', ''), ']', '')) AS cf_ente,
        TRIM(REPLACE(REPLACE(partecipata_codice_fiscale, '[', ''), ']', '')) AS cf_societa,
        anno,
        amministrazione_denominazione AS denominazione_ente,
        partecipata_denominazione AS denominazione_societa,
        amministrazione_settore_istituzionale AS settore_istituzionale_ente,
        amministrazione_macrocategoria AS macrocategoria_ente,
        amministrazione_categoria AS categoria_ente,
        amministrazione_regione_sede AS regione_ente,
        amministrazione_provincia_sede AS provincia_ente,
        amministrazione_comune_sede AS comune_ente,
        partecipata_regione_sede AS regione_societa,
        partecipata_provincia_sede AS provincia_societa,
        partecipata_comune_sede AS comune_societa,
        quota_partecipazione_diretta,
        tipo_controllo,
        partecipazione_indiretta,
        appartenenza_perimetro_tusp,
        appartenenza_perimetro_revisione_periodica,
        partecipata_stato_giuridico AS stato_societa,
        servizio_affidato_1,
        modalita_affidamento_servizio_1,
        importo_impegnato_servizio_1,
        servizio_affidato_2,
        modalita_affidamento_servizio_2,
        importo_impegnato_servizio_2,
        servizio_affidato_3,
        modalita_affidamento_servizio_3,
        importo_impegnato_servizio_3,
        servizio_affidato_4,
        modalita_affidamento_servizio_4,
        importo_impegnato_servizio_4,
        servizio_affidato_5,
        modalita_affidamento_servizio_5,
        importo_impegnato_servizio_5,
        totale_oneri_importo_impegnato AS oneri_impegnati,
        totale_oneri_importo_pagato_c_residui AS oneri_pagati_residui,
        totale_oneri_importo_pagato_c_competenza AS oneri_pagati_competenza
    FROM clean_input
)

SELECT
    cf_ente,
    cf_societa,
    anno,
    denominazione_ente,
    denominazione_societa,
    settore_istituzionale_ente,
    macrocategoria_ente,
    categoria_ente,
    regione_ente,
    provincia_ente,
    comune_ente,
    regione_societa,
    provincia_societa,
    comune_societa,
    quota_partecipazione_diretta,
    tipo_controllo,
    COALESCE(tipo_controllo IS NOT NULL AND tipo_controllo <> 'nessuno', false) AS controllo_pubblico,
    (tipo_controllo IS NOT NULL) AS controllo_dichiarato,
    COALESCE(partecipazione_indiretta = 'SI', false) AS partecipazione_indiretta,
    COALESCE(appartenenza_perimetro_tusp = 'SI', false) AS perimetro_tusp,
    COALESCE(appartenenza_perimetro_revisione_periodica = 'SI', false) AS perimetro_revisione,
    stato_societa,
    CAST(
        (CASE WHEN NULLIF(servizio_affidato_1, '') IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN NULLIF(servizio_affidato_2, '') IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN NULLIF(servizio_affidato_3, '') IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN NULLIF(servizio_affidato_4, '') IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN NULLIF(servizio_affidato_5, '') IS NOT NULL THEN 1 ELSE 0 END)
    AS INTEGER) AS n_servizi_affidati,
    COALESCE(
        NULLIF(servizio_affidato_1, ''),
        NULLIF(servizio_affidato_2, ''),
        NULLIF(servizio_affidato_3, ''),
        NULLIF(servizio_affidato_4, ''),
        NULLIF(servizio_affidato_5, '')
    ) AS servizio_principale,
    CASE
        WHEN NULLIF(servizio_affidato_1, '') IS NOT NULL THEN modalita_affidamento_servizio_1
        WHEN NULLIF(servizio_affidato_2, '') IS NOT NULL THEN modalita_affidamento_servizio_2
        WHEN NULLIF(servizio_affidato_3, '') IS NOT NULL THEN modalita_affidamento_servizio_3
        WHEN NULLIF(servizio_affidato_4, '') IS NOT NULL THEN modalita_affidamento_servizio_4
        WHEN NULLIF(servizio_affidato_5, '') IS NOT NULL THEN modalita_affidamento_servizio_5
    END AS modalita_principale,
    oneri_impegnati,
    oneri_pagati_residui,
    oneri_pagati_competenza,
    CAST(
        COALESCE(importo_impegnato_servizio_1, 0) +
        COALESCE(importo_impegnato_servizio_2, 0) +
        COALESCE(importo_impegnato_servizio_3, 0) +
        COALESCE(importo_impegnato_servizio_4, 0) +
        COALESCE(importo_impegnato_servizio_5, 0)
    AS BIGINT) AS importo_servizi,
    CASE WHEN oneri_impegnati IS NOT NULL THEN 'observed' ELSE 'not_reported' END AS stato_oneri,
    'mef_partecipazioni' AS fonte,
    anno AS anno_rilevazione
FROM base
ORDER BY cf_ente, cf_societa, anno
