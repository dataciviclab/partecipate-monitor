"""Contratto di mart_entity_panel (vedi docs/intelligence/MART_CONTRACTS.md).

I numeri attesi sono misurati sui dati MEF pubblicati al 2026-11-30.
Se cambiano, il test deve fallire: sono regressioni, non soglie.
"""

from pathlib import Path

import duckdb
import pytest

ROOT = Path(__file__).parents[1]
MART = ROOT / "out/data/mart/mef_partecipazioni/mart_entity_panel.parquet"


@pytest.fixture(scope="module")
def con():
    if not MART.exists():
        pytest.skip(f"mart non presente: {MART}")
    c = duckdb.connect()
    c.execute(f"CREATE VIEW p AS SELECT * FROM read_parquet('{MART}')")
    return c


def val(con, sql):
    return con.execute(sql).fetchone()[0]


def test_chiave_univoca(con):
    assert val(con, "SELECT COUNT(*) FROM p") == 32519
    assert val(con, "SELECT COUNT(*) FROM (SELECT DISTINCT cf, anno FROM p)") == 32519


def test_anni(con):
    assert val(con, "SELECT MIN(anno) FROM p") == 2020
    assert val(con, "SELECT MAX(anno) FROM p") == 2023


def test_copertura_2023(con):
    assert val(con, "SELECT COUNT(*) FROM p WHERE anno = 2023") == 7979
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE anno = 2023 AND stato_finanziario = 'observed'
    """) == 6765
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE anno = 2023 AND valore_produzione IS NOT NULL
    """) == 6270


def test_flag_2023(con):
    attesi = {
        "flag_perdita": 1404,
        "flag_pn_negativo": 324,
        "flag_perdita_3anni": 442,
        "flag_liquidazione": 742,
        "flag_concorsuale": 318,
        "flag_inattiva": 257,
        "flag_sospesa": 6,
        "flag_cessata": 1,
    }
    for colonna, atteso in attesi.items():
        assert val(con, f"SELECT COUNT(*) FROM p WHERE anno = 2023 AND {colonna}") == atteso, colonna


def test_perdita_3anni_consecutivi(con):
    # Il flag vale solo su tre anni consecutivi: la window di 3 righe deve coprire
    # esattamente 2 anni di distanza. Protegge dal caso 2020, 2022, 2023.
    assert val(con, """
        WITH x AS (
            SELECT flag_perdita_3anni,
                   MAX(anno) OVER w - MIN(anno) OVER w AS span
            FROM p
            WINDOW w AS (PARTITION BY cf ORDER BY anno ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
        )
        SELECT COUNT(*) FROM x WHERE flag_perdita_3anni AND span <> 2
    """) == 0


def test_stati_completi(con):
    assert val(con, "SELECT COUNT(*) FROM p WHERE stato_finanziario IS NULL") == 0
    assert val(con, "SELECT COUNT(*) FROM p WHERE stato_addetti IS NULL") == 0
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE stato_finanziario = 'observed'
          AND valore_produzione IS NULL
          AND patrimonio_netto IS NULL
          AND entrate_finanziarie IS NULL
    """) == 0


def test_addetti_zero_non_esiste(con):
    assert val(con, "SELECT COUNT(*) FROM p WHERE addetti = 0") == 0


def test_nessun_forward_fill(con):
    # n_anni_osservati non può superare il numero di anni presenti fino a quello corrente.
    assert val(con, """
        WITH x AS (
            SELECT n_anni_osservati,
                   ROW_NUMBER() OVER (PARTITION BY cf ORDER BY anno) AS pos
            FROM p
        )
        SELECT COUNT(*) FROM x WHERE n_anni_osservati > pos
    """) == 0
