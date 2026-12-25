# Intelligence sulle società partecipate

Questo archivio documenta il passaggio dal monitoraggio statistico alla ricostruzione
documentata dei casi. Data di riferimento: 2026-11-30.

## 1. Le tre componenti

| Componente | Prodotto | Dove |
|---|---|---|
| Monitoraggio | panel, mart, indicatori, copertura | `datasets/mef-partecipazioni/` |
| Intelligence | incroci, ipotesi, ricostruzioni, casi | `docs/intelligence/` |
| Conoscenza pubblica | dossier, spiegazioni, domande verificabili | `docs/intelligence/cases/` |

Il valore sta nel passaggio tra le componenti:

1. il monitoraggio individua un'anomalia o una lacuna;
2. l'intelligence ricostruisce la relazione e cerca le fonti;
3. la conoscenza pubblica spiega cosa sappiamo, cosa non sappiamo e perché conta.

Il caso AMA lo mostra: il dato suggeriva un problema di oneri, l'incrocio con il contratto
ha prodotto un divario di €115,8 mln da riconciliare e una perdita spiegata dai costi.

## 2. Struttura

```
docs/intelligence/
├── README.md
├── ENTITY_MODEL.md              modello delle entità e dei collegamenti esterni
├── DATA_MODEL_GAPS.md           lacune del modello dati
├── MART_CONTRACTS.md            contratti dei tre mart
├── INTELLIGENCE_FRAMEWORK.md    framework di analisi
├── SCOUTING_METHODOLOGY.md      metodo di scouting
├── methodology/
│   ├── document-discovery.md    dalla fonte al dossier
│   └── evidence-standard.md     stati, livelli di affermazione, citazione
├── national-findings/
│   ├── 2023-snapshot.md         i numeri nazionali
│   ├── public-flows.md          il vuoto informativo e il distress
│   ├── crosswalk-coverage.md    il CF come chiave
│   └── partecipate-buyer-seller.md  committenti e fornitori (2023)
└── cases/
    ├── ater-provincia-roma.md
    ├── ama-roma.md
    └── golgi-redaelli.md
```

## 3. Stato dei contenuti

| Stato | Significato |
|---|---|
| **verificato** | numeri riprodotti dai mart o letti in documenti primari citati |
| **provvisorio** | analisi con metodo dichiarato, non ancora revisionata |
| **ipotesi** | spiegazione possibile, senza evidenza sufficiente |

I tre dossier sono verificati sui documenti elencati. Le domande aperte sono ipotesi
dichiarate. Nulla in questa cartella è una classifica o un giudizio su persone.

## 4. Regole

- Ogni numero ha documento, sezione o pagina (`methodology/evidence-standard.md`).
- Nessun valore mancante trattato come zero; nessun forward-fill.
- Nessun punteggio composito: i fenomeni si confrontano per insiemi separati.
- Gli aggregati si mostrano con e senza il maggiore contributore.
- Il soggetto si identifica con il codice fiscale, non con il nome.
- "Non reperito" descrive la ricerca, non l'esistenza del documento né la condotta.

## 5. Come riprodurre

```bash
toolkit run mart mef_partecipazioni   # rigenera i tre mart MEF
make run-all                          # batch dataset + compose (mart-only; support 2020-2023)
make run YEARS=latest                 # solo ultimo anno configurato sui dataset MEF
make test                             # contratti dei mart e del compose
```

Le analisi nazionali sono state prodotte con script in
`_local/notes/current/partecipate/` (non pubblicati). Vanno portati nel repo quando
stabilizzati.

## 6. Cosa non c'è

- Dati grezzi, output di pipeline, registri intermedi: restano in `_local/`.
- Appunti, esplorazioni e ipotesi non verificate: restano in `_local/`.
- Pubblicazioni: nessuna. Questo archivio è in revisione.
