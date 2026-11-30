# Standard di evidenza

Regole per ogni affermazione pubblicata nell'intelligence del Lab.
Data: 2026-11-30.

## 1. Stati dell'osservazione

Ogni valore ha uno stato esplicito. Non esistono celle vuote senza significato.

| Stato | Significato |
|---|---|
| `observed` | letto nel documento o nel dato, con fonte |
| `not_available` | il documento esiste ma il valore non è presente |
| `not_reported` | la fonte non riporta la voce (es. MEF senza oneri) |
| `not_applicable` | la voce non si applica al soggetto |
| `not_verified` | il valore è citato ma non controllato sulla fonte primaria |
| `conflicting` | due fonti primarie danno valori diversi |

Un valore mancante non è zero. Un `not_reported` non è un mancato pagamento.
Nessun valore si propaga tra anni (niente forward-fill).

## 2. Livelli di affermazione

| Livello | Definizione | Esempio |
|---|---|---|
| **Dato** | numero letto in un documento, con pagina | "PN 2023: −€21.005.796 (bilancio 2023, SP)" |
| **Finding** | relazione tra dati, con metodo dichiarato | "il gap è €115,8 mln = servizio MEF − ricavi CdS" |
| **Ipotesi** | spiegazione possibile, non verificata | "il gap può includere la TARI" |
| **Possibile violazione** | solo con norma, fatto e nesso documentati | non usato in questa fase |

Un finding non è una violazione. Un'ipotesi non è un finding. La distinzione va scritta,
non lasciata al lettore.

## 3. Citazione

Ogni numero pubblicato ha: documento, sezione o pagina, e fonte nel registro.
Se la pagina non è disponibile, si dichiara (`pagina: n.d.`), non si inventa.
Le fonti secondarie (stampa, schede commerciali) non sostengono un dato contabile.

## 4. Controlli aritmetici

- Somme e differenze si ricalcolano: se il documento riporta un totale diverso dal calcolo,
  si registra lo scarto (es. ATER: A−B = −€15.875.146 contro −€15.875.147 nel PDF, €1).
- I totali si scompongono: nessun aggregato senza il suo maggiore contributore.
  Un dato regionale o nazionale si mostra con e senza il primo caso.
- Le percentuali dichiarano il denominatore.

## 5. Nessun punteggio composito

Non si sommano segnali eterogenei (opacità, perdite, liquidazione) in un indice.
Il confronto tra fenomeni si fa per insiemi separati e intersezioni dichiarate.
Motivo misurato: l'intersezione tra vuoto informativo e distress è 5,8%
(`national-findings/public-flows.md`).

## 6. Cosa un dossier può concludere

Un dossier può concludere:
- **documentato** — la ricostruzione regge sulle fonti;
- **parzialmente documentato** — mancano atti essenziali, elencati;
- **non documentabile oggi** — la fonte primaria non esiste o non è accessibile.

"Non reperito" descrive la ricerca, non l'esistenza del documento e non la condotta del
soggetto. Non si scrive "non esiste" se non si è verificato l'archivio competente.

## 7. Casi e nomi

- Il soggetto si identifica con il codice fiscale, non con il nome (omonimie documentate).
- Le denominazioni storiche si riportano con l'intervallo di anni.
- Se due documenti pubblici danno forme giuridiche diverse, si registra `conflicting`.
