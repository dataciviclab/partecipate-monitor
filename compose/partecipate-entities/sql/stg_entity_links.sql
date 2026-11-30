-- stg_entity_links — aggregazione interna delle 5 fonti esterne
--
-- Una riga per (fonte, chiave esterna): chiave normalizzata a sole cifre,
-- nome scelto in modo deterministico e conteggio dei nomi distinti.
-- `n_nomi_fonte > 1` è un'ambiguità della fonte: la userà mart_entity_links
-- per lo stato `ambiguo`.
--
-- internal: true — materializzata in out/ ma fuori dal contratto pubblico.

WITH src AS (
    SELECT
        'bdap' AS fonte_esterna,
        'anagrafe ente' AS ruolo,
        2026 AS anno_fonte,
        'clean:bdap_anagrafe_enti.denominazione' AS provenienza,
        REGEXP_REPLACE(CAST(cf AS VARCHAR), '[^0-9]', '', 'g') AS chiave_esterna,
        CAST(denominazione AS VARCHAR) AS nome_fonte
    FROM read_parquet('{support.bdap_anagrafe_enti.path}')

    UNION ALL

    SELECT
        'ipa',
        'anagrafe ente',
        2026,
        'clean:ipa_enti.denominazione_ente',
        REGEXP_REPLACE(CAST(codice_fiscale_ente AS VARCHAR), '[^0-9]', '', 'g'),
        CAST(denominazione_ente AS VARCHAR)
    FROM read_parquet('{support.ipa_enti.path}')

    UNION ALL

    SELECT
        'anac',
        'stazione appaltante',
        CAST(REGEXP_EXTRACT(filename, '/(\d{4})/', 1) AS INTEGER),
        'clean:anac_bandi_gara.denominazione_amministrazione_appaltante',
        REGEXP_REPLACE(CAST(cf_amministrazione_appaltante AS VARCHAR), '[^0-9]', '', 'g'),
        CAST(denominazione_amministrazione_appaltante AS VARCHAR)
    FROM read_parquet({support.anac_bandi_gara.clean}, filename = true)

    UNION ALL

    SELECT
        'rna',
        'beneficiario aiuto',
        CAST(REGEXP_EXTRACT(filename, '/(\d{4})/', 1) AS INTEGER),
        'clean:rna_aiuti_stato.denominazione_beneficiario',
        REGEXP_REPLACE(CAST(codice_fiscale_beneficiario AS VARCHAR), '[^0-9]', '', 'g'),
        CAST(denominazione_beneficiario AS VARCHAR)
    FROM read_parquet({support.rna_aiuti_stato.clean}, filename = true)

    UNION ALL

    SELECT
        'siope',
        'anagrafe ente',
        2026,
        'clean:siope_anag_enti_seed.denominazione_ente',
        REGEXP_REPLACE(CAST(codice_fiscale AS VARCHAR), '[^0-9]', '', 'g'),
        CAST(denominazione_ente AS VARCHAR)
    FROM read_parquet('{support.siope_anag_enti_seed.path}')
)

SELECT
    fonte_esterna,
    ruolo,
    anno_fonte,
    provenienza,
    chiave_esterna,
    MAX(nome_fonte) AS nome_fonte,
    COUNT(DISTINCT nome_fonte) AS n_nomi_fonte
FROM src
WHERE LENGTH(chiave_esterna) = 11
  AND chiave_esterna IN (SELECT cf_societa FROM mart_partecipate_entities)
GROUP BY fonte_esterna, ruolo, anno_fonte, provenienza, chiave_esterna
