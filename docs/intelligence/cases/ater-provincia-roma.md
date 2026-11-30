# Caso ATER Provincia di Roma

CF 07756461005 · Azienda Territoriale per l'Edilizia Residenziale Pubblica della Provincia di Roma.
Stato: **documentato**. Data: 2026-11-30.

## 1. Perché è un caso

Non per la perdita, ma per la **rettifica**: il bilancio 2022 corregge gli errori del 2021
secondo l'OIC 29 e riduce il patrimonio netto da €84,4 mln a €9,9 mln. È un caso di
patrimonio che si scopre molto più piccolo di quanto dichiarato.

Attenzione all'omonimia: questo è l'ATER **Provincia** di Roma (CF 07756461005), non l'ATER
del Comune di Roma (CF 00410700587). Le cronache sulla perdita da €119 mln riguardano il
secondo ente e non vanno usate qui.

## 2. Il panel

| Voce | 2020 | 2021 (orig.) | 2021 (ridet.) | 2022 (MEF) | 2022 | 2023 |
|---|---|---|---|---|---|---|
| Valore produzione | €26,84 mln | €23,89 mln | €23,89 mln | €24,01 mln | €24,01 mln | €28,80 mln |
| Costo produzione | €24,77 mln | €25,26 mln | €31,56 mln | €23,07 mln | €36,43 mln | €44,68 mln |
| Risultato operativo | +€2,07 mln | −€1,38 mln | −€7,67 mln | +€0,93 mln | −€12,43 mln | −€15,88 mln |
| Risultato netto | +€0,93 mln | −€2,61 mln | −€8,91 mln | −€3,23 mln | −€13,84 mln | **−€17,02 mln** |
| Patrimonio netto | €87,02 mln | €84,40 mln | **€9,86 mln** | €81,17 mln | −€3,98 mln | **−€21,01 mln** |
| Addetti | 95 | 93 | 93 | 92 | 92 | 109 |

Fonti: `mart_entity_panel` 2020-2021 e colonna "2022 (MEF)"; bilancio 2022 integrato (S56)
per la rideterminazione e la colonna 2022; bilancio 2023 (S29) per il 2023, coincidente con
`mart_entity_panel` 2023.

### Il 2022 nel MEF non è il 2022 del bilancio integrato

Per il 2022 il `mart_entity_panel` riporta valori diversi dal bilancio integrato S56: PN
**+€81,17 mln** invece di **−€3,98 mln**, risultato netto −€3,23 mln invece di −€13,84 mln,
costo della produzione €23,07 mln invece di €36,43 mln. Il valore della produzione e gli
addetti coincidono. Il dato MEF 2022 non recepisce la rettifica OIC 29.

Effetto sul monitor: nel panel il PN passa da +€81,17 mln (2022) a −€21,01 mln (2023) in un
solo esercizio, e `flag_pn_negativo` scatta solo nel 2023, mentre secondo il bilancio integrato
il patrimonio era già negativo a fine 2022. `flag_perdita_3anni` scatta correttamente nel 2023
(perdite 2021, 2022 e 2023 in entrambe le versioni).

Regola generale: il panel MEF registra il bilancio dichiarato nella rilevazione dell'anno e non
recepisce rideterminazioni successive. Per i casi con rettifiche OIC 29 il dossier usa i
bilanci, e segnala la divergenza dal mart.

## 3. La rettifica

La correzione OIC 29 sposta €74,5 mln di patrimonio: il PN 2021 passa da €84.401.318 a
€9.858.780. Il costo della produzione 2021 passa da €25,26 mln a €31,56 mln.

Conseguenza: il 2021 non è un anno in lieve perdita (−€2,6 mln), è un anno in perdita grave
(−€8,9 mln) con un patrimonio quasi azzerato. La serie 2020-2023 va letta solo nella versione
rideterminata.

## 4. 2023: patrimonio negativo e tensione finanziaria

| Voce | 2023 |
|---|---|
| Patrimonio netto | **−€21.005.796** |
| Risultato netto | −€17.022.111 |
| Crediti totali | €69.851.193 |
| Debiti totali | €56.299.450 |
| Liquidità | €2.353.043 |
| Immobilizzazioni | €188.383.731 |
| Svalutazioni crediti | €11.671.923 |
| Accantonamenti rischi | €11.633.164 |

Il patrimonio è negativo, i debiti superano la liquidità di un ordine di grandezza e le
immobilizzazioni (edilizia residenziale pubblica) non sono liquidabili.

Nota di controllo: il PDF riporta A−B = −€15.875.147, il calcolo dà −€15.875.146 (scarto €1).

## 5. Cosa dice e cosa non dice

**Dice**: la società ha eroso il patrimonio in tre esercizi, con perdite crescenti e una
rettifica che ha rivelato un patrimonio molto inferiore. Il 2023 chiude con PN negativo.

**Non dice**: che ci sia un illecito, né che il servizio sia stato reso male. Non dice
nemmeno che il dissesto sia irreversibile: il PN negativo convive con immobilizzazioni
da €188 mln e con un flusso di valore della produzione in crescita (€28,8 mln nel 2023).

## 6. Cosa manca

1. Verifica di quale bilancio 2022 è stato trasmesso alla rilevazione MEF (originario o
   integrato) e se il dato MEF 2022 sia stato poi aggiornato.
2. Relazione del Direttore Generale 2022 e 2023 (S57, S58): reperite, non analizzate.
3. Composizione del fondo svalutazione crediti: 91% del lordo secondo il registro evidenze.
4. Piani di riequilibrio o copertura delle perdite: non reperiti.
5. Confronto con il bilancio dell'ATER Comune di Roma: escluso, ente diverso.

## 7. Fonti

S28 pagina Bilanci (indice), S29 fascicolo bilancio 2023 (KPMG), S56 fascicolo bilancio 2022
integrato (OIC 29), S57-S58 relazioni del Direttore Generale, `mart_entity_panel`.
Evidenze puntuali: `_local/notes/current/partecipate/cases/ATER_EVIDENCE_REGISTER.csv`.
