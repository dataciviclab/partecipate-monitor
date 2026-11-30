# SCOUTING_METHODOLOGY — dalle partecipate ai casi

Data: 2026-11-30 · Dipende da `DATA_MODEL_GAPS.md` e `INTELLIGENCE_FRAMEWORK.md` · Nessun codice

## 1. Principio

Non cerchiamo le società "peggiori". Cerchiamo le **opportunità di ricerca**: situazioni in cui
esiste un segnale, una domanda pubblica rilevante e abbastanza materiale per verificarla.
Un segnale non è un finding. Un finding non è una violazione.

## 2. Le quattro categorie di scouting

### A. Deterioramento

| Regola | Evidenza 2023 |
|---|---|
| PN negativo | 324 società |
| Perdite in 2021, 2022 e 2023 | 442 società |
| In liquidazione, concorsuale o inattiva | 1.323 unità |
| Ricavi in calo > 20% con perdita | da calcolare sul panel |

### B. Esposizione pubblica

| Regola | Evidenza 2023 |
|---|---|
| Oneri > 0 | 1.673 società, €21,45 mld |
| Oneri / valore produzione > 50% | da calcolare (richiede tassonomia flussi) |
| Un ente copre > 80% degli oneri | da calcolare a grano relazione |
| Servizio essenziale affidato | 3.107 società con almeno un servizio |

### C. Opacità informativa

| Regola | Evidenza 2023 |
|---|---|
| Bilancio non approvato | 1.214 società su 7.979 |
| Dati finanziari assenti | 1.709 società su 7.979 |
| Addetti non dichiarati (0 o null) | 2.831 società |
| Ente inadempiente TUSP | 1.813 enti su 11.365 |

### D. Opportunità comparativa

| Regola | Come |
|---|---|
| Stesso ATECO, margine molto diverso | confronto tra mediane di divisione ATECO |
| Stesso servizio, territori diversi | acqua / TPL / rifiuti, per regione |
| Controllate vs minoritarie | stesse dimensioni, controllo diverso |

Le categorie si sovrappongono: una società può essere B + C senza essere A. È il caso più
interessante, non il meno.

## 3. Priorità: quattro assi, nessun giudizio

Ogni candidato riceve quattro valutazioni 0–3, **mostrate separatamente**:

| Asse | 0 | 3 |
|---|---|---|
| Intensità | segnale debole o isolato | segnale forte e documentato |
| Persistenza | episodico | presente su tutti gli anni osservati |
| Rilevanza pubblica | piccola, nessun servizio essenziale | servizio essenziale, molti addetti o molti soldi |
| Investigabilità | nessun documento, dati incoerenti | bilancio, contratti e fonti esterne disponibili |

Regole di ammissibilità:
- somma < 6 → screening base, nessun dossier;
- 6–7 → approfondimento documentale mirato;
- ≥ 8 **e** almeno un asse = 3 → candidato dossier;
- investigabilità = 0 → non si apre un caso, si apre una **segnalazione di gap informativo**.

Il punteggio ordina il lavoro, non gradua le società. In output si pubblicano sempre le quattro
componenti, mai il totale da solo.

## 4. Test di concentrazione (caso Campania)

La concentrazione degli oneri è un segnale da riconoscere, non un giudizio da emettere.
Nel 2023: top 1 = 35,5%, top 10 = 51,7%, top 100 = 85% del totale nazionale.

Comportamento atteso del sistema:
- **riconosce** che un'entità pesa oltre un terzo degli oneri nazionali;
- **non** la classifica come "dipendente" o "critica" per quel solo fatto;
- **chiede** il contesto: natura del flusso, contratto di servizio, popolazione servita, perimetro;
- **verifica** se il valore è un corrispettivo di servizio o un trasferimento.

Il test entra nella suite come caso di regressione: se un domani il sistema produce un ranking
di "dipendenza" da quel numero, il test fallisce.

## 5. Procedura operativa

1. **Universo** — MEF per anno, grano entità, con denominatore dichiarato.
2. **Segnali** — regole A–D sul panel, con anno, valore e stato di osservazione.
3. **Contesto** — settore ATECO, territorio, forma, proprietà, stato giuridico.
4. **Shortlist** — quattro assi, con motivazione scritta per ogni punteggio.
5. **Verifica documentale** — bilancio, sito della società, atti dell'ente, Corte dei conti.
6. **Scheda caso** — finding con evidenze, limiti e domande aperte.

Nessun passo può essere saltato per "arrivare al caso". Se manca l'investigabilità, il prodotto
è un data gap, non un dossier.

## 6. Output: scheda candidato

| Campo | Contenuto |
|---|---|
| `entity` | denominazione e CF |
| `category` | A / B / C / D (anche multiple) |
| `signals` | regole attivate, con anno, valore e stato |
| `context` | settore, territorio, proprietà, stato |
| `axes` | intensità, persistenza, rilevanza, investigabilità |
| `evidence_status` | dato MEF / dato esterno / documento |
| `open_questions` | 3–5 domande verificabili |
| `data_gaps` | cosa manca e come ottenerlo |

## 7. Calibrazione del funnel

| Stadio | Dimensione |
|---|---|
| Universo MEF | 7.979 unità (4.960 società) |
| Con almeno un segnale A o C | da misurare sul panel |
| Shortlist con 4 assi | 30–50 attese |
| Casi con investigabilità sufficiente | 3–5 per ciclo |

Le 30–50 sono una stima di lavoro, non un dato: vanno ricalcolate dopo il primo run.

## 8. Guardrail editoriali

1. **Segnale ≠ finding**: dire "segnale da verificare", non "società problematica".
2. **Contesto obbligatorio**: perdita può essere servizio non remunerativo, norma o scelta dell'ente.
3. **Diritto di replica**: ogni caso cita la fonte e lascia spazio alla risposta.
4. **Nessuna classifica**: si pubblicano casi e domande, non posizioni in graduatoria.
5. **Tre piani distinti**: anomalia statistica, criticità documentale, possibile violazione.
6. **Nessun nome prima della verifica**: la shortlist interna non è pubblica.

## 9. Criteri di esclusione

Società estera o con dati non riconciliabili; unità CO.F senza valore della produzione (schema
non comparabile); meno di 2 anni osservati, salvo segnale di stato giuridico; casi in cui l'unica
evidenza è un campo nullo e non esiste altra fonte.

## 10. Primo ciclo: come scegliere i tre piloti

I settori (acqua, TPL, rifiuti) garantiscono diversità, ma la società va scelta **dopo** lo
screening. Procedura:

1. filtrare le società con servizio affidato nel settore;
2. applicare A–D e i quattro assi;
3. prendere il primo candidato per settore con investigabilità ≥ 2;
4. se un settore non produce candidati, il risultato è "nessun caso", non un caso forzato.

## 11. Prossimo passo tecnico

Il primo run richiede solo i tre mart e le regole A–D: nessun dato esterno. ANAC e RNA servono
dopo, per l'asse investigabilità e per il contesto. Prima del codice vanno fissati i contratti
dei tre mart (colonne, chiavi, stati) e i test di unicità già eseguiti sui dati di origine.
