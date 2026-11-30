# Caso AMA Roma

CF 05445891004 · AMA S.p.A., Roma. Stato: **documentato sui flussi, parziale sul bilancio**.
Data: 2026-11-30.

## 1. Perché è un caso

È il caso che distingue **rappresentazione** e **costo**. Nel 2023 il MEF dichiara €815,9 mln
di servizio e nessun onere, dopo tre anni in cui l'onere era dichiarato; il contratto di servizio dichiara €700,1 mln di ricavi. Il divario
di €115,8 mln non è un mancato incasso: è un dato da riconciliare. La perdita 2023, invece,
nasce dai costi.

## 2. Il flusso

| Voce | Valore |
|---|---|
| Importo servizio MEF 2023 | **€815.887.799** |
| Oneri MEF 2023 | NULL (`not_reported`) |
| Tipo flusso | `servizio_oneri_non_riportati` |
| Ricavi CdS igiene urbana 2023 | **€700.100.000** |
| Differenza | **€115.787.799** |

Fonti: `mart_public_flows`; Agenzia Roma, Rapporto annuale 2024 igiene urbana, Tavola 2.29 (S59).

### Serie 2020-2023

| Anno | Oneri impegnati (Roma Capitale) | Importo servizio | Oneri − servizio | Tipo flusso |
|---|---|---|---|---|
| 2020 | €845.221.222 | €842.059.157 | +€3.162.065 | `onere_non_classificato` |
| 2021 | €1.082.180.092 | €927.026.936 | +€155.153.156 | `onere_non_classificato` |
| 2022 | €901.151.568 | €829.790.217 | +€71.361.351 | `onere_non_classificato` |
| 2023 | NULL | €815.887.799 | n.d. | `servizio_oneri_non_riportati` |

Fonte: `mart_public_flows`.

Fino al 2022 Roma Capitale dichiara oneri impegnati verso AMA **superiori** all'importo del
servizio; nel 2023 il campo è vuoto. Il NULL 2023 è quindi un **cambio di dichiarazione**,
non l'assenza del flusso: il valore "servizi senza oneri" va letto dentro questa serie.

Il campo oneri è vuoto, non zero: non è un mancato pagamento. La differenza può includere
TARI, servizio cimiteriale, diserbo o un perimetro diverso. **Non è riconciliata.**

## 3. Il contratto

Affidamento in house, DAC 52/2015, durata 15 anni, con PEF 2015-2029 (S05, S64).
Il PEF allegato non è stato reperito: il corrispettivo teorico non è stato estratto.
L'unico dato certo è il ricavo effettivo 2023: €700,1 mln.

## 4. L'economia 2023

| Voce | 2022 | 2023 | Variazione |
|---|---|---|---|
| Valore produzione | €800,83 mln | €791,91 mln | −€8,91 mln |
| Costo produzione | €802,78 mln | €845,37 mln | **+€42,59 mln** |
| Costo personale | €341,35 mln | €354,96 mln | +€13,62 mln |
| Risultato | +€0,60 mln | **−€46,49 mln** | |

Fonte: `mart_entity_panel`; risultato confermato dalla relazione sulla gestione 2023 (S03).

Cause dichiarate: inflazione, Contratto di Espansione, maggiore costo di smaltimento
(circa +€35 mln), personale (circa +€14 mln), raccolta differenziata (circa +€11 mln),
corrispettivo in calo (S59).

## 5. La valutazione

| Dimensione | Stato |
|---|---|
| Economica | **squilibrio da costi**: i costi crescono più dei ricavi |
| Patrimoniale | PN €305,37 mln, positivo |
| Finanziaria | liquidità e debiti non estratti |
| Funzione pubblica | igiene urbana di Roma, 7.259 addetti |

Il segnale "servizi senza oneri" **non** è una crisi di incasso: è un problema di
rappresentazione. La perdita è un problema di costi.

## 6. Cosa dice e cosa non dice

**Dice**: il contratto produce €700,1 mln, i costi crescono di €42,6 mln, il risultato
peggiora di €47,1 mln. Nel 2023 il MEF non riporta l'onere corrispondente al servizio,
che fino al 2022 era dichiarato (€845-1.082 mln l'anno).

**Non dice**: che AMA non venga pagata. Non dice che il gap sia un debito dell'amministrazione.
Non dice che la perdita sia dovuta al contratto: le cause dichiarate sono di costo.

## 7. Cosa manca

1. Bilancio 2023 completo: liquidità, debiti, crediti (accesso 403 sulla pagina bilanci, S01).
2. PEF 2015-2029 e corrispettivo teorico.
3. Contratti TARI, cimiteriale e diserbo 2023, per riconciliare il gap.
4. Atto di copertura della perdita 2023.
5. Dati 2024: non presenti nel panel.
6. Motivo del campo oneri vuoto nel 2023: verificare con la rilevazione MEF di Roma Capitale.

## 8. Fonti

S01 pagina Bilanci (accesso negato), S03 relazione sulla gestione 2023, S05 contratto di
servizio, S59 rapporto Agenzia Roma 2024, S64 costi dei servizi, `mart_public_flows`.
Evidenze: `_local/notes/current/partecipate/cases/AMA_EVIDENCE_REGISTER.csv`.
