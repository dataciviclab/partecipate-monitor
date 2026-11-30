# INTELLIGENCE_FRAMEWORK — partecipate pubbliche

Data: 2026-11-30 · Dipende da `DATA_MODEL_GAPS.md` · Nessun codice

## 1. Principio

L'unità di partenza non è l'indicatore, è la **domanda**. Ogni indicatore esiste solo se
risponde a una domanda di intelligence, ha una formula, una fonte, un'unità e un limite
dichiarato. Nessun indice sintetico di "bontà": un profilo multidimensionale, non una classifica.

## 2. Le quattro unità di analisi

| Unità | Chiave | Domanda guida |
|---|---|---|
| Società | `cf, anno` | Come sta economicamente e cosa produce |
| Partecipazione | `cf_ente, cf_società, anno` | Chi possiede cosa, quanto e con quale controllo |
| Amministrazione | `cf_ente, anno` | Quanto investe, trasferisce e controlla |
| Gruppo | non disponibile | Come si distribuiscono risorse nella rete |

Il gruppo è dichiarato qui e **non** implementato: MEF dà solo un flag indiretto SI/NO, senza
controllante intermedia. Finché non c'è il Registro Imprese, il gruppo resta una domanda aperta.

Panel economico e participation panel sono **entità separate**, collegate da CF e anno.

## 3. Regola di definizione operativa

Nessun indicatore entra nel framework senza questa scheda:

| Campo | Esempio |
|---|---|
| Nome | `incidenza_oneri_su_ricavi` |
| Domanda | Quanto la società dipende da risorse pubbliche? |
| Formula | `oneri_impegnati / valore_produzione` |
| Numeratore | somma `totale_oneri_importo_impegnato` a grano relazione |
| Denominatore | `partecipata_valore_della_produzione_co_e_p` |
| Unità | % |
| Anni | 2020–2023, solo valori osservati |
| Fonte | MEF partecipazioni, clean |
| Interpretazione | > 50% segnala forte esposizione, non inefficienza |
| Limite | gli oneri includono corrispettivi di servizio (vedi gap C) |
| Stato | `observed` / `not_reported` / ... |

Lo stato di osservazione è parte della definizione, non un dettaglio: un indicatore calcolato
su un valore `not_reported` non è un indicatore.

## 4. I sei domini

### D1. Solidità economica
**Domanda**: quali società presentano deterioramenti persistenti?
**Calcolabile oggi**: margine (`risultato / valore_produzione`), PN negativo, perdite consecutive,
variazione del valore della produzione, variazione del PN (solo anni osservati).
**Segnali**: 3+ perdite consecutive, PN < 0, contrazione ricavi > 20% su 2 anni.
**Limite**: niente debito né liquidità. Per le 584 unità in CO.F esistono solo entrate/uscite.

### D2. Dipendenza pubblica
**Domanda**: quanto dipendono dalle risorse degli enti?
**Calcolabile oggi**: `oneri / valore_produzione`, oneri per addetto, concentrazione degli oneri
su un solo ente, presenza di servizi affidati.
**Segnali**: incidenza > 50%, un ente che copre > 80% degli oneri, oneri in crescita a ricavi stabili.
**Limite**: gli oneri non sono solo trasferimenti. La concentrazione nazionale è alta (top 1 =
35,5%, top 100 = 85%): un valore alto va sempre letto nel contesto, non come giudizio.

### D3. Proprietà e controllo
**Domanda**: chi controlla realmente?
**Calcolabile oggi**: quota diretta, tipo di controllo, numero di enti, flag indiretta.
**Segnali**: quote frammentate senza controllo dichiarato, controllo congiunto su servizi essenziali.
**Limite**: un salto solo. Nessuna catena societaria, nessun controllo effettivo oltre il dichiarato.

### D4. Efficienza gestionale
**Domanda**: quali risultati rispetto alle risorse?
**Calcolabile oggi**: `costo_personale / valore_produzione`, `valore_produzione / addetti`,
`costo_produzione / valore_produzione`.
**Segnali**: costo del personale > 60% del valore della produzione, produttività molto sotto il
benchmark di settore (ATECO) o territoriale.
**Limite**: nessun output fisico (mc d'acqua, km, tonnellate). L'efficienza resta un proxy.

### D5. Governance
**Domanda**: come vengono esercitati i controlli e rispettati gli obiettivi?
**Calcolabile oggi**: numero incarichi, spesa per rappresentante, ratio F/M, % incarichi gratuiti,
concentrazione della spesa, numero amministratori e organi di controllo.
**Segnali**: concentrazione anomala dei compensi, gender gap elevato, organi sproporzionati.
**Limite**: compensi dichiarati solo per 2.306 società su 4.818 nel 2023.

### D6. Trasparenza
**Domanda**: dove mancano informazioni necessarie al controllo?
**Calcolabile oggi**: bilancio approvato sì/no, quota di campi finanziari nulli, adempienza TUSP,
presenza di dati su servizi e oneri.
**Segnali**: bilancio non approvato, `financial_data_status != observed`, ente inadempiente.
**Limite**: assenza di dato ≠ violazione. È una domanda, non un giudizio.

## 5. Schema standard del finding

| Campo | Contenuto |
|---|---|
| `entity` | società o ente, con CF |
| `unit` | società / partecipazione / amministrazione |
| `finding` | la questione in una frase |
| `evidence` | campi e anni usati, con query o documento |
| `period` | esercizi osservati |
| `severity` | 1–3, quanto è rilevante il segnale |
| `confidence` | 1–3, solidità e copertura dell'evidenza |
| `context` | spiegazioni alternative (servizio non remunerativo, norma, ciclo) |
| `data_gaps` | cosa manca per chiudere la questione |
| `research_question` | la prossima verifica |
| `status` | da verificare / verificato / archiviato |

Separare sempre tre cose: **anomalia statistica**, **criticità documentale**, **possibile
violazione normativa**. Non sono la stessa cosa e non hanno lo stesso onere di prova.

## 6. Cosa non faremo

- Nessun punteggio unico che ordina le società.
- Nessun indicatore senza formula, stato e limite.
- Nessun "trasferimento" o "costo per i cittadini" calcolato dagli oneri.
- Nessun gruppo societario finché non c'è la fonte.
- Nessun confronto tra settori diversi senza normalizzazione dichiarata.
- Nessuna concentrazione trasformata automaticamente in criticità.

## 7. Ordine di costruzione

1. `mart_entity_panel` — solo campi disponibili, con `measure_status`.
2. `mart_participation_panel` — bipartito ente → società, un salto.
3. `mart_public_flows` — oneri per tipo, con tassonomia esplicita.
4. Benchmark di settore — dopo i primi tre, non prima.

Il framework è pronto per gli indicatori solo quando i tre mart hanno un contratto stabile.
