# Fornitori e committenti: l'intreccio tra partecipate e acquisti pubblici

Data: 2026-11-30 · Dati pubblicati (registry 2020-2026) · Sola lettura
Riproducibile: `partecipate-buyer-seller.sql`

## 1. La domanda

Quanto è intrecciato il sistema degli acquisti pubblici con quello delle società
partecipate? E quali soggetti compaiono contemporaneamente come committenti e
come fornitori della pubblica amministrazione?

## 2. Il risultato in una riga

Nel 2023, **959 società** sono sia stazioni appaltanti sia destinatarie di
importi di servizio dichiarati al MEF, per **€8,486 miliardi** — il **58,9%**
del totale dei servizi dichiarati. Sono lo stesso soggetto su due lati del
rapporto economico pubblico.

## 3. Metodo

- **Entità**: `partecipate_entities`, una riga per codice fiscale (9.387).
- **Committente**: `entity_links` con `fonte_esterna = 'anac'` e
  `anno_fonte = 2023` (almeno una procedura bandita nel 2023).
- **Fornitore**: `mart_public_flows`, anno 2023, `importo_servizio > 0`
  (importo dichiarato dal MEF, non un pagamento).
- **Chiave**: codice fiscale esatto; la coerenza del nome è usata come
  controllo di identità, non come chiave.

## 4. Identità: tre livelli

| Sottoinsieme | Entità | Importo servizio | Quota del totale 2023 |
|---|---|---|---|
| Stazioni appaltanti 2023 con servizio MEF | 1.338 | €12,687 mld | 88,1% |
| di cui nome ANAC coerente | **1.072** | €10,727 mld | 74,5% |
| di cui nome ANAC **e** BDAP coerenti | **959** | **€8,486 mld** | **58,9%** |

- Totale stazioni appaltanti nel 2023: 2.337. L'intersezione è il 57,3%.
- Totale servizi dichiarati nel 2023: €14,407 mld.
- Stati ANAC delle 1.338: 1.072 coerenti, 252 da verificare (€1,635 mld),
  14 ambigui (€0,325 mld).
- Presenza in BDAP: 1.313 su 1.338. Stati BDAP: 1.138 coerenti (€9,891 mld),
  175 da verificare (€2,773 mld), 25 non presenti (€0,023 mld).

Il claim pubblico usa il livello più stretto (959 / €8,486 mld). Gli altri due
sono il limite superiore, dichiarato.

## 5. Perimetro: cosa sono quei miliardi

| Tipo di flusso | Relazioni | Importo |
|---|---|---|
| `onere_non_classificato` | 1.985 | €6,654 mld |
| `servizio_oneri_non_riportati` | 7.870 | €5,169 mld |
| `corrispettivo_servizio` | 1.890 | €0,864 mld |

Sono importi di servizio del censimento MEF, non pagamenti ricevuti.

## 6. Chi sono

Per controllo pubblico (ultimo anno): **922 entità controllate** (€11,444 mld,
90,2% dell'importo) e 416 non controllate (€1,243 mld). I primi 10 valgono il
31,7% del totale.

| Società | Servizio 2023 | Regione |
|---|---|---|
| AMA Roma | €815,9 mln | Lazio |
| ATM Milano | €777,6 mln | Lombardia |
| Roma Mobilità | €658,8 mln | Lazio |
| Hera | €350,4 mln | Emilia-Romagna |
| Cotral | €296,5 mln | Lazio |
| Alia Servizi Ambientali | €293,4 mln | Toscana |
| RAI Way | €247,5 mln | Lazio |
| RetiAmbiente | €222,4 mln | Toscana |
| ASIA Napoli | €181,2 mln | Campania |
| Veritas | €178,5 mln | Veneto |

Sono soprattutto multiutility e aziende di trasporto e rifiuti: soggetti che per
natura comprano e vendono servizi pubblici.

## 7. Cosa dice e cosa non dice

**Dice**: una quota dominante dei servizi pubblici dichiarati nel 2023 va a
soggetti che nello stesso anno bandiscono gare come stazioni appaltanti. Il
fenomeno è concentrato in società controllate e in pochi grandi operatori.

**Non dice** che queste amministrazioni acquistino da sé stesse. Non dice che
esista un conflitto di interessi. Le due fonti misurano due ruoli dello stesso
CF, non una transazione tra la stessa coppia di soggetti.

## 8. Limiti

- ANAC misura "almeno una procedura nel 2023", non tutti gli acquisti.
- Il MEF misura importi dichiarati, non pagamenti.
- Il match è sul CF esatto; la coerenza del nome è una proxy. Restano 252 + 14
  casi ANAC e 175 BDAP da verificare.
- Il sottoinsieme stretto dipende dalla normalizzazione dei nomi: con i nomi
  grezzi sarebbe più piccolo.
- Nessuna inferenza causale.

## 9. Verso il terzo lato: chi vince

Il catalogo espone anche `anac_aggiudicatari`: 3.821 entità hanno almeno un
match (2.842 come operatore economico monosoggettivo, 435 mandanti, 350
mandatarie). È uno snapshot 2026 e contiene **entrambi i lati** (SA e operatori):
per il "chi vince" va filtrato su `ruolo`/`tipo_soggetto`. Non è incluso in
questo finding.
