# DATA_MODEL_GAPS — partecipate pubbliche

Data: 2026-11-30 · Evidenze: query GCS sui layer `clean`/`mart` · Specifica versionata, nessun codice

## 0. Decisione MEF-first

| Aspetto | Decisione |
|---|---|
| Fonte iniziale | MEF |
| Unità del panel | società × esercizio |
| Unità dell'intelligence | ente × società × esercizio |
| Debito e liquidità | non disponibili, **non stimati** |
| Dati storici | solo osservazioni effettivamente presenti |
| Forward-fill | vietato |
| Restatement | conservati e documentati |
| Fonti aggiuntive | integrabili dopo, senza rompere le chiavi |

Panel economico e participation panel restano separati, collegati da identificativi e anno.

La dimensione identità delle società e i collegamenti verso le fonti esterne sono
specificati in `ENTITY_MODEL.md`.

## 1. Cosa c'è, al grano giusto

| Dataset | Grano | Anni | Righe 2023 |
|---|---|---|---|
| `mef_partecipazioni` | ente × partecipata × anno | 2020–2023 | 53.656 |
| `mef_rappresentanti_partecipate` | incarico × anno | 2018–2023 | 16.785 |
| `mef_adempimenti` | ente × anno | 2020–2023 | 11.365 |

Il grano ricco è nel clean: quote, tipo di controllo, servizi (5 slot), oneri, stato giuridico,
perimetro TUSP, esito della ricognizione. Il mart per-società lo perde.

## 2. L'universo non è "7.979 società"

2023, distinct CF per forma giuridica: SRL 2.361, SPA 1.504, consortili 793, cooperative 302 →
**4.960 società**. Poi fondazioni 990, consorzi 620, enti pubblici 492, associazioni 487,
aziende speciali 213, altre non societarie 160, società estere 31.

Contabilità: 7.364 unità CO.E.P, 584 CO.F, 31 senza tipo; i due regimi non sono sommabili senza
mappa. **Regola**: dichiarare sempre il denominatore — unità MEF (7.979), società (4.960), con
bilancio CO.E.P (6.270).

## 3. Stati di osservazione (non solo NULL)

| Stato | Significato | Esempio |
|---|---|---|
| `observed` | valore presente nella fonte | PN 2023 = 1.250.000 |
| `not_available` | il campo non esiste nella fonte | debito finanziario |
| `not_reported` | il campo esiste ma è vuoto | PN NULL |
| `not_applicable` | non pertinente per quella società | CO.F su unità CO.E.P |
| `not_verified` | valore presente ma non confermato | match esterno non validato |
| `conflicting` | rilevazioni discordanti | i 10 ri-statement 2019/2020 |

Implementazione: valore NULL + `measure_status` + `source_reference` + `source_version`.
**Una società senza debito disponibile non è una società senza debito.**

## 4. Verifica A — perimetro ISTAT

Report ISTAT "Le partecipate pubbliche in Italia — anno 2023" (25/02/2026, p. 2): **8.323 unità**,
**962.748 addetti** — confermato. Dentro: 5.756 imprese Industria/servizi (922.138 addetti),
1.796 agricole/non profit/istituzioni pubbliche, 135 non classificate, 636 non attive. Controllo
pubblico: 3.546 imprese; enti locali: 3.508 (428.222 addetti).

Le 8.323 ISTAT **non** sono le 7.979 MEF: il confrontabile è ~5.756 contro ~4.960 società.
Nessun join per nome o CF; microdati ISTAT non pubblici. Il raccordo è ricerca, non pipeline.

## 5. Verifica B — le serie storiche sono un ricordo parziale

Il file 2023 contiene anche i risultati 2020 e 2019. Test contro il file 2020:

| Confronto | CF in comune | Identici | Diversi | Con null |
|---|---|---|---|---|
| 2020 | 7.028 | 2.811 | 10 | 4.207 |
| 2019 | 7.028 | 2.822 | 10 | 4.196 |

Solo ~2.800 società hanno un valore verificato in entrambi i file. Panel solo su cf × anno
osservati, senza forward-fill. I 10 divergenti restano osservazioni distinte (`conflicting`):

| Società | 2020 | Nel file 2023 |
|---|---|---|
| Napoli Holding S.r.l. | 202.211 | 1.711.653 |
| Prometeo S.p.A. | 0 | 916.615 |
| Velletri Servizi S.p.A. | 163.616 | −163.616 |
| Umbriafiere S.p.A. | 0 | −295.337 |
| Forze Idrauliche Alto Cadore S.r.l. | 0 | 36.273 |

## 6. Verifica C — "oneri" non significa "trasferimenti"

Oneri per relazione: 653 CF nel 2023 con valori diversi tra amministrazioni. Su 5.389 righe con
oneri > 0, **2.313** hanno oneri uguali alla somma dei 5 importi di servizio, **579** hanno oneri
senza importo di servizio. Totali: **€21,45 mld** oneri vs **€14,41 mld** servizi.

Concentrazione nazionale 2023: top 1 = **35,5%**, top 10 = **51,7%**, top 100 = **85%**.

Sommarla come "dipendenza pubblica" è fuorviante: serve una tassonomia dei flussi prima di
qualsiasi indicatore.

## 7. Matrice di disponibilità per dominio

| Dominio | Oggi | Fonte mancante |
|---|---|---|
| Solidità economica | **disponibile** (risultato, PN, produzione) | — |
| Dipendenza pubblica | **parziale** (oneri, servizi, concentrazione) | tassonomia flussi |
| Proprietà e controllo | **parziale, un salto** | Registro Imprese per i gruppi |
| Efficienza gestionale | **parziale** (proxy di costo) | output fisici di servizio |
| Governance | **parziale** (incarichi, compensi aggregati) | obiettivi e valutazioni |
| Trasparenza | **parziale** (bilancio sì/no, campi nulli) | documenti e tempi |
| Servizi pubblici | **assente** | contratti, tariffe, qualità |

## 8. Campi assenti che il framework presuppone

Debito finanziario, liquidità, oneri finanziari, cash flow, capex, tariffa, qualità del servizio, perdite di rete, passeggeri/km, raccolta differenziata, contratti e documento di bilancio. Quindi `mart_entity_panel` non può avere `financial_debt` e `liquidity_indicators`.

## 9. Proprietà: grafo a un salto

`partecipazione_indiretta` è solo `SI`/`NO`, senza controllante intermedia. Quote 2023: 1.613 al
100%, 1.159 tra 50 e 99%, 4.269 sotto il 50%, 938 nulle. `mart_participation_panel` è un grafo
bipartito ente → società; il gruppo richiede visure e non va promesso.

## 10. Controlli di unicità (eseguiti)

| Controllo | Risultato |
|---|---|
| Grano clean `(anno, ente, società)` | 210.145 gruppi = 210.145 righe → **0 duplicati** |
| Grano entità `(cf, anno)` | 32.519 cf-anno; **0** con più forme, **0** con più stati |
| Metriche per cf-anno | **0** cf con PN/risultato/addetti discordanti |
| Identità | 9.387 CF; 1.663 (18%) con più denominazioni; 19 nomi su 11.186 con più CF |

Il `MAX()` del mart attuale non distorce oggi, ma è un contratto implicito da rendere esplicito.

## 11. Regole di aggregazione

1. Entità: `(cf, anno)`. Relazione: `(cf_ente, cf_società, anno)`.
2. Oneri sommabili solo a grano relazione; roll-up per società ammesso, per ente no se duplicato.
3. `addetti = 0` è `not_reported`: 2.831 CF hanno 0 o null.
4. Le 938 quote nulle sono `not_reported`, non zero.
5. `roe` con PN ≤ 0 diventa un flag (221 casi nel 2023).

## 12. Verifiche aperte

Match rate ANAC e RNA per CF (da misurare); licenza e accesso ai bilanci del Registro Imprese;
quale valore prevale nei 10 ri-statement; tavole ISTAT per il raccordo; copertura dei servizi
affidati (3.107 CF su 7.979 nel 2023).

## 13. Contratti dei tre mart

| Mart | Chiave | Contiene | Non contiene |
|---|---|---|---|
| `mart_entity_panel` | `cf, anno` | risultato, PN, ricavi, personale, addetti, flag, stato | debito, liquidità, capex, tariffa |
| `mart_participation_panel` | `cf_ente, cf_società, anno` | quota, controllo, servizi, oneri, stato | gruppi, catene |
| `mart_public_flows` | `cf_ente, cf_società, anno, tipo_flusso` | importi per natura, fonte, regola | somma automatica oneri + servizi |
