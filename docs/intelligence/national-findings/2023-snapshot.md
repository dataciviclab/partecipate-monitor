# Snapshot nazionale 2023

Fonte: i tre mart di `mef_partecipazioni` (dati MEF 2020-2023). Riproduzione: `toolkit run mart`.
Data di riferimento: 2026-11-30.

## 1. Base osservata

| Indicatore | Valore |
|---|---|
| Società nel panel 2023 | 7.979 |
| CF distinti 2020-2023 | 9.387 |
| CF a 11 cifre (2023) | 7.946 (99,6%) |
| Anni coperti | 2020, 2021, 2022, 2023 |

## 2. Flussi finanziari 2023

| Voce | Valore |
|---|---|
| Oneri impegnati | **€21,45 mld** |
| Pagato di competenza | €17,78 mld |
| Importo servizi dichiarati | €14,41 mld |
| Oneri non classificati | **95,4%** degli impegnati |
| Relazioni servizio senza oneri | 9.465, su 1.645 società, **€6,04 mld** (41,9% dei servizi) |

La quasi totalità degli oneri non è riconciliata con un servizio. Non è un errore di
costruzione del mart: è il dato MEF che espone un importo senza la voce corrispondente.

## 3. Segnali economici

| Indicatore | Valore |
|---|---|
| Società con PN negativo | 324 |
| Società con perdita in 3 anni consecutivi | 442 |
| Società in liquidazione | 742 |
| Società in procedura concorsuale | 318 |
| Insieme "distress" (almeno un flag) | **1.510** |
| Società con servizio > valore produzione | 127 |
| Intersezione stretta | **10** su 127 (€26,0 mln) |
| Intersezione allargata | **96** su 1.645 (€149,3 mln) |

Il risultato metodologico: **opacità e distress sono in larga parte ortogonali** (5,8% di
sovrapposizione). Non vanno sommati in un indice unico.

## 4. Copertura delle fonti esterne

| Fonte | Match sul CF della partecipata (base 2023) |
|---|---|
| BDAP | 81,2% (6.449) |
| RNA 2023 | 39,1% (3.110) |
| ANAC 2023 | 28,7% (2.283) |
| IPA 2026 | 27,9% (2.215) |
| SIOPE 2026 | 6,6% (526) |

Dettaglio e controllo qualità: `crosswalk-coverage.md`.

## 5. Come si legge questo snapshot

- **Non è una classifica.** Nessun indicatore produce un ordine di criticità.
- **Non è una stima di mancati pagamenti.** Un onere non riportato è un campo vuoto.
- **Non è una serie storica comparabile** senza controllare i cambi di perimetro MEF.
- I dati 2023 sono l'ultimo anno disponibile al 2026-11-30.

## 6. Collegamenti

- `public-flows.md` — il vuoto informativo e il suo incrocio con il distress.
- `crosswalk-coverage.md` — il CF come chiave e la sua qualità.
- `../ENTITY_MODEL.md` — la dimensione identità che rende stabili i collegamenti.
- `../MART_CONTRACTS.md` — i contratti dei tre mart.
