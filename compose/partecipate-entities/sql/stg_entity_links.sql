-- stg_entity_links — aggregazione interna delle 5 fonti esterne
--
-- Una riga per (fonte, chiave esterna, anno): chiave normalizzata a sole
-- cifre, nome scelto in modo deterministico, conteggio dei nomi **normalizzati**
-- distinti (non grezzi: "ACME S.P.A." e "ACME SPA" sono la stessa forma).
-- `n_nomi_fonte > 1` è un'ambiguità reale della fonte: la userà
-- mart_entity_links per lo stato `ambiguo`.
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
        CAST(REGEXP_EXTRACT(REPLACE(filename, CHR(92), '/'), '/(\d{4})/', 1) AS INTEGER),
        'clean:anac_bandi_gara.denominazione_amministrazione_appaltante',
        REGEXP_REPLACE(CAST(cf_amministrazione_appaltante AS VARCHAR), '[^0-9]', '', 'g'),
        CAST(denominazione_amministrazione_appaltante AS VARCHAR)
    FROM read_parquet({support.anac_bandi_gara.clean}, filename = true)

    UNION ALL

    SELECT
        'rna',
        'beneficiario aiuto',
        CAST(REGEXP_EXTRACT(REPLACE(filename, CHR(92), '/'), '/(\d{4})/', 1) AS INTEGER),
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
),

norm AS (
    -- Se la fonte espone il CF come numero, il cast perde gli zeri iniziali:
    -- un codice di 10 cifre viene riportato a 11. Nessun CF viene scartato
    -- in silenzio per questo motivo.
    SELECT
        fonte_esterna,
        ruolo,
        anno_fonte,
        provenienza,
        CASE
            WHEN LENGTH(chiave_esterna) = 10 AND REGEXP_MATCHES(chiave_esterna, '^[0-9]+$')
                THEN LPAD(chiave_esterna, 11, '0')
            ELSE chiave_esterna
        END AS chiave_esterna,
        nome_fonte,
        TRIM(REGEXP_REPLACE(
            REGEXP_REPLACE(
                REGEXP_REPLACE(UPPER(nome_fonte), '[^A-Z0-9 ]', ' ', 'g'),
                '\b(S P A|S R L|S C A R L|S C R L|S N C|S A S|SPA|SRL|SCARL|SCRL|SNC|SAS|'
                'SOCIETA|COOPERATIVA|COOP|CONSORZIO|FONDAZIONE|ISTITUZIONE|AZIENDA|ENTE|'
                'IN LIQUIDAZIONE)\b', ' ', 'g'
            ),
            '\s+', ' ', 'g'
        )) AS nome_norm
    FROM src
)

SELECT
    fonte_esterna,
    ruolo,
    anno_fonte,
    provenienza,
    chiave_esterna,
    MAX(nome_fonte) AS nome_fonte,
    MAX(nome_norm) AS nome_norm,
    COUNT(DISTINCT nome_norm) AS n_nomi_fonte
FROM norm
WHERE LENGTH(chiave_esterna) = 11
  AND chiave_esterna IN (SELECT cf FROM mart_partecipate_entities)
GROUP BY fonte_esterna, ruolo, anno_fonte, provenienza, chiave_esterna
