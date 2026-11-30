# MART_CONTRACTS — i tre mart dell'intelligence

Data: 2026-11-30 · Dipende da `DATA_MODEL_GAPS.md` e `INTELLIGENCE_FRAMEWORK.md`
Stato: contratto di implementazione · Nessun codice

## 1. Vincoli tecnici

- Toolkit: mart multi-anno con `mart.tables[].years` + `source_layer: clean`. Il runner unisce i
  parquet degli anni e li espone come `clean_input`; l'output è **dataset-level**:
  `out/data/mart/<dataset>/<name>.parquet`.
- Pubblicazione: `gs://dataciviclab-mart/partecipate-pubbliche/<slug>/<table>.parquet`; lettura
  con `load_mart_flat(slug, table)`.
- `mart_partecipate`, `mart_rappresentanti`, `mart_adempimenti` **restano invariati**: i nuovi
  mart si aggiungono, la dashboard non si tocca.
- Nomi colonna in italiano snake_case, come i mart esistenti. Niente inglese.
- CF normalizzato: VARCHAR, senza parentesi, come nella fonte dopo `TRIM(REPLACE(...))`.
- Nessun indicatore di priorità in questa fase: solo modello dati e test.

## 2. `mart_entity_panel`

Chiave: `(cf, anno)`. Anni: `[2020, 2021, 2022, 2023]`. Righe attese: 32.519.

| Colonna | Tipo | Fonte / regola |
|---|---|---|
| `cf` | VARCHAR | `partecipata_codice_fiscale` normalizzato |
| `anno` | INTEGER | partizione |
| `denominazione` | VARCHAR | unica per cf-anno (verificato: 0 conflitti) |
| `forma_giuridica` | VARCHAR | `partecipata_forma_giuridica` |
| `stato_giuridico` | VARCHAR | `partecipata_stato_giuridico` |
| `anno_costituzione` | BIGINT | `partecipata_anno_di_costituzione` |
| `divisione_ateco` | VARCHAR | `partecipata_divisione_ateco` |
| `settore_attivita` | VARCHAR | `partecipata_settore_attivita` |
| `regione_sede`, `provincia_sede`, `comune_sede` | VARCHAR | sede della partecipata |
| `nazione` | VARCHAR | `partecipata_nazione` |
| `tipo_contabilita` | VARCHAR | CO.E.P / CO.F |
| `valore_produzione` | DOUBLE | `partecipata_valore_della_produzione_co_e_p` |
| `costo_produzione` | BIGINT | `partecipata_costo_della_produzione_co_e_p` |
| `costo_personale` | BIGINT | `partecipata_costo_del_personale_co_e_p` |
| `risultato_esercizio` | BIGINT | `partecipata_risultato_d_esercizio_co_e_p` |
| `patrimonio_netto` | BIGINT | `partecipata_patrimonio_netto_co_e_p` |
| `addetti` | BIGINT | `partecipata_numero_di_addetti`; 0 → NULL |
| `entrate_finanziarie` | BIGINT | `partecipata_totale_entrate_co_f` (solo CO.F) |
| `uscite_finanziarie` | BIGINT | `partecipata_totale_uscite_co_f` (solo CO.F) |
| `stato_finanziario` | VARCHAR | enum: `observed` / `not_reported` / `not_applicable` (blocco del regime applicabile) |
| `stato_addetti` | VARCHAR | `observed` / `not_reported` |
| `flag_perdita` | BOOLEAN | `risultato_esercizio < 0` se observed |
| `flag_pn_negativo` | BOOLEAN | `patrimonio_netto < 0` se observed |
| `flag_perdita_3anni` | BOOLEAN | 3 anni **consecutivi**, tutti con risultato negativo |
| `n_anni_osservati` | BIGINT | anni osservati nella finestra corrente + 2 |
| `flag_liquidazione` | BOOLEAN | stato = "In liquidazione volontaria o scioglimento" |
| `flag_concorsuale` | BOOLEAN | stato = "Soggetta a procedure concorsuali" |
| `flag_inattiva` | BOOLEAN | stato = "Inattiva" |
| `flag_sospesa` | BOOLEAN | stato = "Sospesa" |
| `flag_cessata` | BOOLEAN | stato = "Cessata" |
| `fonte` | VARCHAR | `mef_partecipazioni` |
| `anno_rilevazione` | INTEGER | anno del file sorgente |

Regole: `not_applicable` per CO.F sulle colonne CO.E.P e viceversa; mai forward-fill.
`flag_perdita_3anni` è `true` solo con tre anni consecutivi osservati, altrimenti `false` +
`n_anni_osservati`. Non scatta su tre osservazioni non contigue (es. 2020, 2022, 2023).

## 3. `mart_participation_panel`

Chiave: `(cf_ente, cf_societa, anno)`. Anni: `[2020..2023]`. Righe attese: 210.145.

| Colonna | Tipo | Fonte / regola |
|---|---|---|
| `cf_ente` | VARCHAR | `amministrazione_codice_fiscale` |
| `cf_societa` | VARCHAR | `partecipata_codice_fiscale` |
| `anno` | INTEGER | partizione |
| `denominazione_ente`, `denominazione_societa` | VARCHAR | fonte |
| `settore_istituzionale_ente`, `macrocategoria_ente`, `categoria_ente` | VARCHAR | fonte |
| `regione_ente`, `provincia_ente`, `comune_ente` | VARCHAR | fonte |
| `regione_societa`, `provincia_societa`, `comune_societa` | VARCHAR | fonte |
| `quota_partecipazione_diretta` | DOUBLE | fonte; NULL → `not_reported` |
| `tipo_controllo` | VARCHAR | fonte |
| `controllo_pubblico` | BOOLEAN | tipo in {solitario, congiunto, analogo}; escluso "nessuno"; `false` anche se `tipo_controllo` è NULL → leggere con `controllo_dichiarato` |
| `controllo_dichiarato` | BOOLEAN | `tipo_controllo` valorizzato; `false` = dato non dichiarato, non assenza di controllo |
| `partecipazione_indiretta` | BOOLEAN | SI/NO |
| `perimetro_tusp` | BOOLEAN | SI/NO |
| `perimetro_revisione` | BOOLEAN | SI/NO |
| `stato_societa` | VARCHAR | `partecipata_stato_giuridico` |
| `n_servizi_affidati` | INTEGER | slot 1–5 non vuoti |
| `servizio_principale` | VARCHAR | primo slot non vuoto |
| `modalita_principale` | VARCHAR | modalità del primo slot |
| `oneri_impegnati` | BIGINT | `totale_oneri_importo_impegnato` |
| `oneri_pagati_residui` | BIGINT | `totale_oneri_importo_pagato_c_residui` |
| `oneri_pagati_competenza` | BIGINT | `totale_oneri_importo_pagato_c_competenza` |
| `importo_servizi` | BIGINT | somma dei 5 `importo_impegnato_servizio_*` |
| `stato_oneri` | VARCHAR | `observed` / `not_reported` |
| `fonte`, `anno_rilevazione` | VARCHAR, INTEGER | provenienza |

Nessuna riga aggregata per società: il roll-up è a carico del consumatore, con regola esplicita.

## 4. `mart_public_flows`

Chiave: `(cf_ente, cf_societa, anno, tipo_flusso)`. Anni: `[2020..2023]`.

`tipo_flusso` assume **solo** valori osservabili nella fonte:

| Valore | Regola | Righe 2023 |
|---|---|---|
| `corrispettivo_servizio` | oneri > 0 e oneri = importo_servizi | 2.313 |
| `onere_non_classificato` | oneri > 0 e (servizi = 0 o oneri ≠ servizi) | 3.076 |
| `servizio_oneri_non_riportati` | oneri NULL e importo_servizi > 0 | 9.465 |

Zero espliciti non esistono: 0 righe con oneri = 0 e servizi > 0. Il campo vuoto non distingue
"nessun onere" da "non comunicato", quindi la classe si chiama `non_riportati`, non `senza_onere`.

Contributi e ricapitalizzazioni **non** sono distinguibili dal MEF: non si creano categorie.
Restano `not_available` finché non esiste una fonte che li separi.

| Colonna | Tipo | Regola |
|---|---|---|
| `cf_ente`, `cf_societa`, `anno`, `tipo_flusso` | VARCHAR/INT | chiave |
| `importo_impegnato` | BIGINT | valorizzato per i tipi con oneri |
| `importo_pagato_residui` | BIGINT | valorizzato per i tipi con oneri |
| `importo_pagato_competenza` | BIGINT | valorizzato per i tipi con oneri |
| `importo_servizio` | BIGINT | valorizzato quando > 0, per tutti i tipi |
| `regola_classificazione` | VARCHAR | testo della regola applicata |
| `fonte`, `anno_rilevazione` | VARCHAR, INTEGER | provenienza |

**Gli importi non sono sommabili tra tipi né tra colonne**: per `corrispettivo_servizio`
`importo_impegnato` e `importo_servizio` sono lo stesso denaro.

## 5. Provenienza e conflitti

I 10 valori divergenti non possono stare nel panel (chiave unica). Vanno in una tabella ausiliaria
`mart_entity_source_conflicts`, chiave `(cf, anno, campo, fonte)`, con `valore`, `fonte`,
`anno_rilevazione`, `stato = conflicting`. Non è un mart di intelligence: è provenienza.

## 6. Test obbligatori

| Test | Asserzione |
|---|---|
| T1 unicità entità | `count(*) = count(distinct cf, anno)`; 32.519 righe |
| T2 unicità partecipazione | `count(*) = count(distinct cf_ente, cf_societa, anno)`; 210.145 |
| T3 unicità flussi | `count(*) = count(distinct cf_ente, cf_societa, anno, tipo_flusso)` |
| T4 copertura | 2023: 6.765 `stato_finanziario = observed` (include i 584 CO.F con entrate), 6.270 con `valore_produzione` |
| T5 somme flussi | 2023: `importo_impegnato` = 21.453.964.813, `importo_servizio` = 14.407.208.039 |
| T6 partizione flussi | 2023: 2.313 + 3.076 + 9.465 = 14.854 righe flusso |
| T7 conflitti | i 10 divergenti presenti in `mart_entity_source_conflicts` |
| T8 concentrazione | top 1 = 35,5% ± 0,1; nessun output di ranking |
| T9 stati | nessun NULL senza `stato_*` valorizzato |
| T10 compatibilità | `mart_partecipate` invariato: 7.979 righe 2023 |

## 7. Modifiche a `dataset.yml` (schema, non codice)

```yaml
mart:
  tables:
    - name: "mart_entity_panel"
      sql: "sql/mart_entity_panel.sql"
      years: [2020, 2021, 2022, 2023]
      source_layer: clean
    - name: "mart_participation_panel"
      sql: "sql/mart_participation_panel.sql"
      years: [2020, 2021, 2022, 2023]
      source_layer: clean
    - name: "mart_public_flows"
      sql: "sql/mart_public_flows.sql"
      years: [2020, 2021, 2022, 2023]
      source_layer: clean
```

Validation: `primary_key` come da chiavi, `not_null` su chiavi e `anno`, `min_rows` 30.000 /
200.000 / 10.000.

## 8. Non-goals

- Niente debito, liquidità, capex, tariffa.
- Niente gruppi societari o catene.
- Niente punteggio di priorità.
- Niente modifiche alla dashboard o alle pagine esistenti.
- Niente join ANAC/RNA in questa fase.
