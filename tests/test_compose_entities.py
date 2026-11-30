"""Contratto del compose partecipate_entities (vedi docs/intelligence/ENTITY_MODEL.md).

I numeri attesi sono misurati sul clean MEF 2020-2023 al 2026-11-30.
Se cambiano, il test deve fallire: sono regressioni, non soglie.
"""

from pathlib import Path

import duckdb
import pytest

ROOT = Path(__file__).parents[1]
MART = ROOT / "out/data/mart/partecipate_entities/2026"


@pytest.fixture(scope="module")
def con():
    if not MART.exists():
        pytest.skip(f"compose non eseguito: {MART}")
    c = duckdb.connect()
    c.execute(f"CREATE VIEW e AS SELECT * FROM read_parquet('{MART}/mart_partecipate_entities.parquet')")
    c.execute(f"CREATE VIEW n AS SELECT * FROM read_parquet('{MART}/mart_entity_names.parquet')")
    c.execute(f"CREATE VIEW l AS SELECT * FROM read_parquet('{MART}/mart_entity_links.parquet')")
    return c


def val(con, sql):
    return con.execute(sql).fetchone()[0]


def cf_valid(cf: str) -> bool:
    if len(cf) != 11 or not cf.isdigit():
        return False
    tot = 0
    for i, ch in enumerate(cf[:10]):
        d = int(ch)
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        tot += d
    return (10 - tot % 10) % 10 == int(cf[10])


def test_conteggi(con):
    assert val(con, "SELECT COUNT(*) FROM e") == 9387
    assert val(con, "SELECT COUNT(*) FROM n") == 11420


def test_chiave_univoca(con):
    assert val(con, "SELECT COUNT(*) FROM (SELECT cf FROM e GROUP BY 1 HAVING COUNT(*) > 1)") == 0


def test_ogni_entita_ha_un_nome(con):
    assert val(con, """
        SELECT COUNT(*) FROM e
        WHERE cf NOT IN (SELECT cf FROM n)
    """) == 0


def test_stato_identificazione(con):
    attesi = {
        "verificato": 9336,
        "non_verificato": 36,
        "non_standard": 9,
        "segnaposto": 6,
    }
    for stato, atteso in attesi.items():
        assert val(con, f"SELECT COUNT(*) FROM e WHERE stato_identificazione = '{stato}'") == atteso, stato


def test_checksum_cf_verificati(con):
    cfs = [r[0] for r in con.execute("SELECT cf FROM e WHERE stato_identificazione = 'verificato'").fetchall()]
    assert len(cfs) == 9336
    assert [cf for cf in cfs if not cf_valid(cf)] == []


def test_n_denominazioni_coerente(con):
    # n_denominazioni conta le forme distinte; names può avere più righe se un
    # nome scompare e riappare (201 CF al 2026-11-30: A → B → A).
    assert val(con, """
        SELECT COUNT(*) FROM e
        WHERE n_denominazioni <> (
            SELECT COUNT(DISTINCT denominazione) FROM n WHERE n.cf = e.cf
        )
    """) == 0
    assert val(con, """
        SELECT COUNT(*) FROM (SELECT n_denominazioni, COUNT(*) c FROM e GROUP BY 1)
        WHERE n_denominazioni NOT IN (1, 2, 3, 4)
    """) == 0


def test_intervalli_nomi(con):
    assert val(con, "SELECT COUNT(*) FROM n WHERE anno_a IS NOT NULL AND anno_a < anno_da") == 0
    # nessuna sovrapposizione tra nomi diversi dello stesso CF
    assert val(con, """
        SELECT COUNT(*) FROM n a
        JOIN n b ON a.cf = b.cf AND a.denominazione < b.denominazione
        WHERE a.anno_da <= COALESCE(b.anno_a, 9999)
          AND b.anno_da <= COALESCE(a.anno_a, 9999)
    """) == 0


def test_caso_rinomina(con):
    rows = con.execute("""
        SELECT denominazione, anno_da, anno_a FROM n
        WHERE cf = '01834320689' ORDER BY anno_da
    """).fetchall()
    assert rows == [
        ("FARMACIA COMUNALE DI CITTA' SANT'ANGELO S.R.L.", 2020, 2021),
        ("TRIBUZIO MOBILITY SRL", 2022, None),
    ]


def test_nessun_forward_fill(con):
    # anno_prima <= anno_ultima e anni osservati coerenti con l'intervallo
    assert val(con, "SELECT COUNT(*) FROM e WHERE anno_prima_osservazione > anno_ultima_osservazione") == 0
    assert val(con, """
        SELECT COUNT(*) FROM e
        WHERE n_anni_osservati > anno_ultima_osservazione - anno_prima_osservazione + 1
    """) == 0


def test_links_conteggi(con):
    assert val(con, "SELECT COUNT(*) FROM l") == 46398
    attesi = {"bdap": 7433, "rna": 18790, "anac": 17344, "ipa": 2281, "siope": 550}
    for fonte, atteso in attesi.items():
        assert val(con, f"SELECT COUNT(*) FROM l WHERE fonte_esterna = '{fonte}'") == atteso, fonte


def test_links_chiave_e_provenienza(con):
    assert val(con, """
        SELECT COUNT(*) FROM (
            SELECT cf, fonte_esterna, anno_fonte FROM l GROUP BY 1,2,3 HAVING COUNT(*) > 1
        )
    """) == 0
    assert val(con, "SELECT COUNT(*) FROM l WHERE provenienza IS NULL OR provenienza = ''") == 0
    assert val(con, "SELECT COUNT(*) FROM l WHERE stato_match = 'verificato'") == 0
    assert val(con, """
        SELECT COUNT(*) FROM l
        WHERE cf NOT IN (SELECT cf FROM e)
    """) == 0


def test_links_ambigui(con):
    attesi = {"rna": 1058, "anac": 380, "siope": 5, "bdap": 1, "ipa": 0}
    for fonte, atteso in attesi.items():
        assert val(con, f"SELECT COUNT(*) FROM l WHERE fonte_esterna = '{fonte}' AND stato_match = 'ambiguo'") == atteso, fonte


def test_links_casi_noti(con):
    # fonte esterna con nome discorde: IPA associa il CF di Digitalog a Uirnet
    assert val(con, """
        SELECT COUNT(*) FROM l
        WHERE cf = '08645111009' AND fonte_esterna = 'ipa'
          AND anno_fonte = 2026 AND stato_match = 'da_verificare'
    """) == 1
    # match coerente su BDAP
    assert val(con, """
        SELECT COUNT(*) FROM l
        WHERE cf = '04748121003' AND fonte_esterna = 'bdap'
          AND anno_fonte = 2026 AND stato_match = 'coerente'
    """) == 1


def test_links_serie_annuale(con):
    # ANAC e RNA sono panel 2020-2026; gli altri tre restano snapshot 2026.
    for fonte in ("anac", "rna"):
        assert val(con, f"SELECT COUNT(DISTINCT anno_fonte) FROM l WHERE fonte_esterna = '{fonte}'") == 7
        assert val(con, f"SELECT MIN(anno_fonte) FROM l WHERE fonte_esterna = '{fonte}'") == 2020
        assert val(con, f"SELECT MAX(anno_fonte) FROM l WHERE fonte_esterna = '{fonte}'") == 2026
    for fonte in ("bdap", "ipa", "siope"):
        assert val(con, f"SELECT COUNT(DISTINCT anno_fonte) FROM l WHERE fonte_esterna = '{fonte}'") == 1
    # almeno una società presente in 3 anni ANAC diversi
    assert val(con, """
        SELECT COUNT(*) FROM (
            SELECT cf FROM l WHERE fonte_esterna = 'anac' GROUP BY 1 HAVING COUNT(*) >= 3
        )
    """) > 0


def test_controllo_dichiarato(con):
    # Regola: aggregazione sull'ultimo anno per ente ("almeno un ente dichiara"),
    # non ARG_MAX che salta i NULL e pesca un anno precedente.
    assert val(con, "SELECT COUNT(*) FROM e WHERE controllo_dichiarato_ultimo") == 7127
    assert val(con, "SELECT COUNT(*) FROM e WHERE NOT controllo_dichiarato_ultimo") == 2260
    assert val(con, "SELECT COUNT(*) FROM e WHERE controllo_pubblico_ultimo") == 4195
    assert val(con, """
        SELECT COUNT(*) FROM e
        WHERE controllo_pubblico_ultimo AND NOT controllo_dichiarato_ultimo
    """) == 0
    # regressione: ultimo anno senza dichiarazione, un anno prima sì.
    assert con.execute("""
        SELECT controllo_dichiarato_ultimo, controllo_pubblico_ultimo
        FROM e WHERE cf = '02745550794'
    """).fetchall() == [(False, False)]
    # misto nello stesso anno: 8 "nessuno" + 3 controlli → pubblico true.
    assert con.execute("""
        SELECT controllo_dichiarato_ultimo, controllo_pubblico_ultimo
        FROM e WHERE cf = '00035130079'
    """).fetchall() == [(True, True)]


def test_varianti_v1(con):
    # v1: solo nomi MEF e un solo tipo_variante (ENTITY_MODEL §4).
    assert val(con, "SELECT COUNT(*) FROM n WHERE fonte <> 'mef'") == 0
    assert val(con, "SELECT COUNT(*) FROM n WHERE tipo_variante <> 'osservata_nel_tempo'") == 0
