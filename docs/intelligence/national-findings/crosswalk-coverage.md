# Copertura e qualità del crosswalk CF

Fonti: ANAC bandi 2023, RNA aiuti 2023, IPA enti 2026, BDAP anagrafe enti 2026,
SIOPE anagrafe enti 2026. Base: CF delle partecipate in `mart_entity_panel`.
Data: 2026-11-30.

## 1. Copertura (base 2023: 7.946 CF a 11 cifre)

| Fonte | CF distinti fonte | Match | Su MEF | Su fonte |
|---|---|---|---|---|
| BDAP anagrafe enti | 37.260 | 6.449 | **81,2%** | 17,3% |
| RNA aiuti 2023 | 838.784 | 3.110 | 39,1% | 0,4% |
| ANAC bandi 2023 | 22.473 | 2.283 | 28,7% | 10,2% |
| IPA enti 2026 | 23.775 | 2.215 | 27,9% | 9,3% |
| SIOPE anagrafe enti 2026 | 13.582 | 526 | 6,6% | 3,9% |

BDAP è la bridge table: oltre al CF espone `codice_ente_ipa`, `codice_ente_siope`,
`codice_ente_istat_s13` e `id_ente`.

Per tipo di controllo (2023): BDAP incrocia l'86,9% delle controllate e il 76,2% delle
minoritarie; RNA 46,2% e 33,1%; ANAC 36,5% e 22,1%.

## 2. Qualità del match

Il match sul CF è esatto, ma **esatto non significa corretto**. La verifica confronta la
denominazione MEF con quella della fonte, su 15.999 coppie (tutti gli anni 2020-2023):

| Classe | Coppie | Quota |
|---|---|---|
| Coerente (nome uguale o contenuto) | 13.193 | 82,5% |
| Parziale (≥2 token in comune) | 2.122 | 13,3% |
| Rinomina (nome MEF di un altro anno coerente) | 221 | 1,4% |
| Alias/acronimo | 12 | 0,1% |
| **Da verificare** | **451** | **2,8%** |

Per fonte, quota da verificare: ANAC 4,5%, IPA 4,5%, BDAP 2,4%, RNA 1,8%, SIOPE 0,7%.
La coda è più alta dove la fonte è un registro di contratti o di enti, non un'anagrafe.

## 3. Cosa mostra la coda

**Rinomina, non falso match.** CF `01834320689`: "Farmacia Comunale di Città Sant'Angelo
S.r.l." nel 2020-2021, "Tribuzio Mobility S.r.l." nel 2022, stessa regione e stesso ATECO.
Il CF regge, il nome cambia. Stesso schema per `03988160960` (Amiacque → Cap Evolution).

**Falso match della fonte esterna.** CF `08645111009` è di Digitalog S.p.A. (Roma, software).
Un documento di trasparenza del Comune di Livorno lo attribuisce a Uirnet S.p.A. Il CF nel
documento è sbagliato: il match è tecnicamente esatto e semanticamente errato.

**Omonimie.** Almeno quattro soggetti si chiamano "Roma Multiservizi" con CF diversi
(`04748121003`, `13612341001`, `02231470598`, `17472341001`). Un join sul nome li
unirebbe.

**Ambiguità della fonte.** In RNA 443 CF compaiono con più di una denominazione: il campo
può contenere il nome del progetto invece del beneficiario (es. `92067000346` →
"ecsel 2019 cnit braine"). Il match CF resta valido, il nome no.

## 4. Codici non standard

Su 9.387 CF distinti (2020-2023): 9.336 a 11 cifre con checksum valido (0 errori),
9 a 11 caratteri con lettere (soggetti esteri), 6 segnaposto letterali, 36 codici a 16
caratteri non riconducibili (istituzioni, soggetti esteri).

I segnaposto (`0000000000000000`, `1234567891023456`, `02438750586XXXXX`) non identificano
alcun soggetto e vanno esclusi dai join, non silenziosamente trattati come entità.

## 5. Regole che ne derivano

1. Il CF è la chiave; il nome non lo è mai.
2. Ogni corrispondenza ha fonte, anno e stato (`ENTITY_MODEL.md`, §6).
3. Un match esatto con nome discorde è `da_verificare`, non `verificato`.
4. I segnaposto sono esclusi e contati, non eliminati senza traccia.
5. La copertura si misura su una base dichiarata (2023: 7.946 CF a 11 cifre).

## 6. Coda di verifica

451 coppie in `_local/notes/current/partecipate/CF_REVIEW_QUEUE.csv` (lista di lavoro, non
pubblicata). Non tutte sono errori: la classe "da verificare" include forme non riconducibili
dalla normalizzazione. Serve una verifica manuale a campione prima di dichiarare un tasso di
errore.

## 7. Limiti

- ANAC: il CF è la stazione appaltante, non il beneficiario del contratto.
- RNA: `elemento_aiuto` può includere importi cumulati o duplicati.
- IPA, BDAP e SIOPE sono snapshot 2026, non 2023.
- Il match CF non prova la stessa entità giuridica in caso di CF riusato o errato.
