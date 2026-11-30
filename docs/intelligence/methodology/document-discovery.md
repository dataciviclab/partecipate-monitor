# Document discovery

Come si passa da un segnale quantitativo a una ricostruzione documentata, senza inventare
fonti. Data: 2026-11-30.

## 1. Sequenza

1. **Segnale** — il monitoraggio individua un'anomalia o una lacuna (es. servizio senza oneri).
2. **Anagrafica** — identità del soggetto: CF, denominazione, soci, forma giuridica.
3. **Documenti** — bilancio, contratto di servizio, atti dell'ente, contenzioso.
4. **Ricostruzione** — timeline con atti e date, non con notizie.
5. **Dossier** — solo se i documenti reggono; altrimenti si chiude con "non documentabile oggi".

## 2. Classi di documento

| Classe | Esempi | Uso |
|---|---|---|
| Anagrafica | visura, Registro Imprese, BDAP, IPA | identità e soci |
| Contabile | bilancio d'esercizio, relazione sulla gestione | valori economici e patrimoniali |
| Contrattuale | contratto di servizio, PEF, delibera di affidamento | rapporto ente-società |
| Regolatoria | pareri Corte dei Conti, delibere comunali/regionali | percorso decisionale |
| Giudiziaria | sentenze, atti di liquidazione, procedure | contenzioso e stato |
| Contesto | stampa, rapporti istituzionali | solo contesto, mai dato contabile |

Una fonte secondaria non sostiene un numero: al massimo orienta la ricerca dell'atto.

## 3. Registro delle fonti

Ogni documento censito ha: id, tipo, titolo, editore, data, URL, pagine rilevanti, stato
(`reperito`, `reperito parzialmente`, `non reperito`, `non estratto`), cosa documenta,
limite. Il registro è la prova della ricerca: senza registro, "non reperito" non è credibile.

La ricognizione 2026-11-30 ha censito 61 fonti primarie su 8 candidati: 54 reperite e
7 reperite parzialmente.

## 4. Regole di ricerca

- Si cerca prima la fonte primaria (atto, bilancio, parere), poi la secondaria.
- Un URL non verificato non entra nel registro.
- Se il documento è un PDF non estraibile, si registra `non estratto`, non si cita a memoria.
- Le date si prendono dall'atto, non dalla notizia che lo racconta.

## 5. Ambiguità da sciogliere prima di scrivere

Tre trappole viste nei dati reali:

1. **Omonimia.** "ATER Roma" indica due enti diversi: ATER Provincia di Roma (CF
   07756461005) e ATER del Comune di Roma. Le cronache sulla perdita da €119 mln
   riguardano il secondo: usarle per il primo sarebbe un errore.
2. **Ridenominazione.** Roma TPL è diventata SERV dopo TEVERE TPL; il CF resta, il nome no.
3. **Forma giuridica discordante.** Documenti comunali del 2023-2024 chiamano Roma
   Multiservizi "s.r.l." mentre Registro Imprese e bilanci dicono S.p.A.: si registra come
   `conflicting`, non si sceglie in silenzio.

## 6. Quando un caso è pronto

Un caso è pronto per il dossier se esistono almeno: bilancio dell'ultimo esercizio,
atto di affidamento o contratto, e una fonte che spieghi lo stato (liquidazione, perdita,
contenzioso). Se manca uno dei tre, il caso resta `parziale` o `bloccato`, con l'elenco
di ciò che manca.

## 7. Cosa non si fa

- Non si colma un dato mancante con una stima non dichiarata.
- Non si attribuisce a un soggetto un documento che nomina un omonimo.
- Non si trasforma una notizia in un atto.
- Non si apre un dossier per riempire una lista: si apre quando i documenti ci sono.

## 8. Riferimenti

- `evidence-standard.md` — stati, livelli di affermazione, citazione.
- `../national-findings/` — i risultati che generano i segnali.
- `../cases/` — i dossier chiusi con questo metodo.
