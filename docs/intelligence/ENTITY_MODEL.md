# ENTITY_MODEL — identità delle società partecipate

Stato: **implementata** nel compose `compose/partecipate-entities/` (2026-11-30):
9.387 entità, 11.420 varianti di nome, 46.398 collegamenti esterni.
Riferimenti: `DATA_MODEL_GAPS.md`, `MART_CONTRACTS.md`.

## 1. Ruolo nel modello

Il monitoraggio ha una unità di analisi: la **relazione ente × società × anno**
(`mart_participation_panel`). Il modello delle entità non la sostituisce: aggiunge la
**dimensione identità**, cioè il soggetto che in quella relazione occupa il lato società.

Senza questa dimensione il codice fiscale della partecipata è un campo tra tanti, non una
chiave. Con questa dimensione diventa il punto di raccordo tra MEF, BDAP, IPA, ANAC, RNA e
SIOPE.

| Artefatto | Granularità | Ruolo |
|---|---|---|
| `partecipate_entities` | una riga per società | dimensione identità |
| `partecipate_entity_names` | una riga per variante di denominazione | storia del nome |
| `partecipate_entity_links` | una riga per collegamento a fonte esterna e anno | provenienza delle corrispondenze |
| `mart_participation_panel` | ente × società × anno | unità di analisi (invariata) |

## 2. Perché servono tre artefatti e non uno

Tre fatti misurati sul panel MEF 2020-2023:

1. **Il nome cambia, il CF no.** 1.663 CF su 9.387 (17,7%) hanno più di una denominazione:
   1.512 con due, 144 con tre, 7 con quattro. Esempio verificato: CF `01834320689` è
   "Farmacia Comunale di Città Sant'Angelo S.r.l." nel 2020-2021 e "Tribuzio Mobility S.r.l."
   nel 2022, stessa regione e stesso ATECO. Un nome unico cancellerebbe la storia.
2. **Il nome non identifica.** Con "Roma Multiservizi" circolano almeno quattro soggetti con
   CF diversi: `04748121003` (S.p.A. in liquidazione), `13612341001` (cooperativa in
   liquidazione giudiziale), `02231470598` (S.r.l., formazione), `17472341001` (S.r.l.s.).
   Un join sul nome produrrebbe un falso positivo certo.
3. **Il codice esterno può sbagliare.** Il CF `08645111009` è di Digitalog S.p.A.; un
   documento di trasparenza del Comune di Livorno lo attribuisce a Uirnet S.p.A. Il
   collegamento va quindi registrato con fonte, data e stato, non come "match = sì".

Da qui la regola: **il CF è la chiave, il nome è un attributo versionato, il collegamento
esterno è una relazione con provenienza.**

## 3. `partecipate_entities`

| Colonna | Tipo | Semantica |
|---|---|---|
| `cf` | VARCHAR | chiave primaria, `semantic_type: fiscal_code` |
| `denominazione_corrente` | VARCHAR | nome dell'ultima osservazione |
| `forma_giuridica_corrente` | VARCHAR | ultima osservazione |
| `stato_giuridico_corrente` | VARCHAR | attiva, liquidazione, concorsuale, inattiva, cessata |
| `anno_prima_osservazione` | INTEGER | primo anno nel panel |
| `anno_ultima_osservazione` | INTEGER | ultimo anno nel panel |
| `n_anni_osservati` | INTEGER | anni distinti con almeno un dato |
| `n_denominazioni` | INTEGER | varianti distinte osservate |
| `n_enti_partecipanti_max` | INTEGER | massimo numero di enti soci in un anno |
| `controllo_pubblico_ultimo` | BOOLEAN | almeno un ente, nell'ultimo anno, dichiara un controllo ≠ `nessuno` |
| `controllo_dichiarato_ultimo` | BOOLEAN | almeno un ente, nell'ultimo anno, dichiara `tipo_controllo`; `false` = non dichiarato |
| `regione_sede_corrente` | VARCHAR | ultima osservazione |
| `divisione_ateco_corrente` | VARCHAR | ultima osservazione |
| `stato_identificazione` | VARCHAR | vedi §5 |
| `fonte` | VARCHAR | `mef_partecipazioni` |
| `anno_rilevazione` | INTEGER | anno del dato MEF usato |

**Regola del controllo (ultimo anno).** Gli attributi societari sono presi
nell'ultimo anno osservato. Il controllo è per relazione ente-società, quindi
nello stesso anno enti diversi possono dichiarare cose diverse (1.695 CF nel
2026-11-30): la regola è "almeno un ente dichiara". Non si usa `ARG_MAX`, che
salta i NULL e può pescare un anno precedente. Misurato: 7.127 CF con almeno
una dichiarazione, 2.260 senza; 4.195 con almeno un controllo ≠ `nessuno`.

## 4. `partecipate_entity_names`

| Colonna | Tipo | Semantica |
|---|---|---|
| `cf` | VARCHAR | FK verso `partecipate_entities` |
| `denominazione` | VARCHAR | forma come riportata dalla fonte |
| `denominazione_normalizzata` | VARCHAR | maiuscolo, senza forma giuridica, senza punteggiatura |
| `anno_da` | INTEGER | primo anno in cui la forma è osservata |
| `anno_a` | INTEGER | ultimo anno; NULL se ancora in uso |
| `fonte` | VARCHAR | `mef`, `bdap`, `ipa`, `anac`, `rna`, `siope` |
| `tipo_variante` | VARCHAR | vedi sotto |
| `stato` | VARCHAR | `osservata`, `verificata`, `non_verificata` |

`tipo_variante`:
- `osservata_nel_tempo` — il MEF cambia nome allo stesso CF;
- `forma_giuridica` — varia solo la forma (S.p.A. → S.r.l., "in liquidazione");
- `alias_acronimo` — sigla e denominazione estesa (ARSIAL, SAGAT, IGEA);
- `nome_esterno` — la fonte esterna usa una forma diversa;
- `errore_probabile` — la forma non è riconducibile al soggetto (richiede verifica).

**v1 (2026-11-30)**: `partecipate_entity_names` contiene solo nomi MEF
(`fonte = 'mef'`) e `tipo_variante` vale sempre `osservata_nel_tempo`. Gli altri
valori sono riservati all'integrazione delle denominazioni esterne, che oggi
vivono in `entity_links.nome_fonte` e non in questa tabella.

## 5. `stato_identificazione`

Misurato sul panel 2020-2023 (9.387 CF distinti):

| Valore | Criterio | CF |
|---|---|---|
| `verificato` | 11 cifre numeriche, checksum valido | 9.336 |
| `non_standard` | 11 caratteri con lettere (soggetti esteri) | 9 |
| `segnaposto` | valori letterali noti, es. `0000000000000000`, `1234567891023456` | 6 |
| `non_verificato` | 16 caratteri non riconducibili (codici istituzione, soggetti esteri) | 36 |

Sui 9.336 CF numerici il checksum italiano è valido per **tutti**: 0 errori. Il problema non
è la qualità del codice, è la sua copertura (51 CF non standard) e la sua assenza.

## 6. `partecipate_entity_links`

Chiave: `(cf, fonte_esterna, anno_fonte)`. Per le fonti annuali (ANAC, RNA)
la tabella è un panel di presenza 2020-2026; per gli snapshot (BDAP, IPA, SIOPE)
ha una sola annualità.

| Colonna | Tipo | Semantica |
|---|---|---|
| `cf` | VARCHAR | FK |
| `fonte_esterna` | VARCHAR | `bdap`, `ipa`, `anac`, `rna`, `siope` |
| `chiave_esterna` | VARCHAR | CF o codice dell'ente nella fonte |
| `tipo_chiave` | VARCHAR | `fiscal_code`, `codice_ipa`, `codice_siope`, `id_ente`, `codice_istat_s13` |
| `anno_fonte` | INTEGER | anno dell'osservazione nella fonte |
| `metodo_match` | VARCHAR | `cf_esatto`, `cf_esatto_nome_coerente`, `cf_esatto_nome_discorde`, `bridge_bdap` |
| `stato_match` | VARCHAR | `verificato`, `coerente`, `da_verificare`, `ambiguo`, `errato` |
| `provenienza` | VARCHAR | file, tabella e colonna di origine |
| `note` | VARCHAR | motivo dello stato |

Regole:
- un link `verificato` richiede una fonte documentale o una verifica manuale registrata;
- un link è **per fonte e per relazione**, non un flag globale "match";
- `stato_match = errato` si conserva: serve a non ripetere l'errore;
- nessun link dedotto dal nome.

`ambiguo` = la fonte associa più **nomi normalizzati** allo stesso CF: le
varianti di scrittura (`ACME S.P.A.` / `ACME SPA`) non contano. Misurato al
2026-11-30: ANAC 380, RNA 1.058, BDAP 1, SIOPE 5, IPA 0. Con i nomi grezzi
sarebbero 1.041 e 1.652: la differenza è tutta punteggiatura e forme legali.

## 7. Copertura misurata (base 2023, 7.946 CF a 11 cifre)

| Fonte | Match CF | Su MEF | Su fonte |
|---|---|---|---|
| BDAP anagrafe enti | 6.449 | 81,2% | 17,3% |
| RNA aiuti 2023 | 3.110 | 39,1% | 0,4% |
| ANAC bandi 2023 | 2.283 | 28,7% | 10,2% |
| IPA enti 2026 | 2.215 | 27,9% | 9,3% |
| SIOPE anagrafe enti 2026 | 526 | 6,6% | 3,9% |

BDAP è la bridge table: espone `codice_ente_ipa`, `codice_ente_siope`,
`codice_ente_istat_s13` e `id_ente`, quindi collega MEF a IPA e SIOPE.

Sull'intero panel 2020-2026 (implementazione al 2026-11-30) i collegamenti sono
46.398 **presenze** (cf × fonte × anno, non società distinte): ANAC 17.344 su 7
annualità, RNA 18.790 su 7 annualità, BDAP 7.433, IPA 2.281, SIOPE 550. L'unione delle annualità porta la copertura da 2.337 a
3.491 società per ANAC e da 3.398 a 5.573 per RNA: la sola annualità 2023
perdeva circa metà delle società collegate.

## 8. Controlli di unicità e qualità (accettazione)

Il build è valido solo se:

1. `cf` è unico in `partecipate_entities`.
2. Ogni entità ha almeno una riga in `partecipate_entity_names`.
3. Ogni `cf` dei link esiste in `partecipate_entities`.
4. Nessun link ha `stato_match = verificato` senza `provenienza`.
5. Il numero di entità è uguale ai CF distinti del panel (9.387 al 2026-11-30).
6. Le entità con `stato_identificazione = verificato` hanno checksum valido (0 eccezioni).
7. `n_denominazioni` coincide con il conteggio delle varianti.
8. Nessun valore finanziario è propagato tra anni (niente forward-fill): il modello
   delle entità non contiene dati economici.

## 9. Cosa il modello non fa

- Non introduce un punteggio di qualità dell'entità.
- Non decide se un collegamento è "vero": lo dichiara con uno stato.
- Non sostituisce la partecipazione come unità di analisi.
- Non riempie i CF mancanti per analogia.
