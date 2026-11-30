"""Contratto di mart_participation_panel (vedi docs/intelligence/MART_CONTRACTS.md).

I numeri attesi sono misurati sui dati MEF pubblicati al 2026-11-30.
"""

from pathlib import Path

import duckdb
import pytest

ROOT = Path(__file__).parents[1]
MART = ROOT / "out/data/mart/mef_partecipazioni/mart_participation_panel.parquet"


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
    assert val(con, "SELECT COUNT(*) FROM p") == 210145
    assert val(con, "SELECT COUNT(*) FROM (SELECT DISTINCT cf_ente, cf_societa, anno FROM p)") == 210145


def test_anni(con):
    assert val(con, "SELECT MIN(anno) FROM p") == 2020
    assert val(con, "SELECT MAX(anno) FROM p") == 2023


def test_grano_2023(con):
    assert val(con, "SELECT COUNT(*) FROM p WHERE anno = 2023") == 53656
    assert val(con, "SELECT COUNT(DISTINCT cf_ente) FROM p WHERE anno = 2023") == 8360
    assert val(con, "SELECT COUNT(DISTINCT cf_societa) FROM p WHERE anno = 2023") == 7979


def test_oneri_2023(con):
    assert val(con, "SELECT SUM(oneri_impegnati) FROM p WHERE anno = 2023") == 21453964813
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE anno = 2023 AND stato_oneri = 'observed'
    """) == 6564


def test_controllo_e_servizi_2023(con):
    assert val(con, "SELECT COUNT(*) FROM p WHERE anno = 2023 AND controllo_pubblico") == 18015
    assert val(con, "SELECT COUNT(*) FROM p WHERE anno = 2023 AND NOT controllo_dichiarato") == 10278
    assert val(con, "SELECT COUNT(*) FROM p WHERE controllo_pubblico AND NOT controllo_dichiarato") == 0
    assert val(con, "SELECT COUNT(*) FROM p WHERE anno = 2023 AND n_servizi_affidati > 0") == 18281


def test_flag_booleani_completi(con):
    for colonna in ("controllo_pubblico", "controllo_dichiarato", "partecipazione_indiretta", "perimetro_tusp", "perimetro_revisione"):
        assert val(con, f"SELECT COUNT(*) FROM p WHERE {colonna} IS NULL") == 0, colonna


def test_servizi_coerenti(con):
    assert val(con, "SELECT MIN(n_servizi_affidati) FROM p") == 0
    assert val(con, "SELECT MAX(n_servizi_affidati) FROM p") == 5
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE (n_servizi_affidati = 0) <> (servizio_principale IS NULL)
    """) == 0


def test_cf_normalizzati(con):
    assert val(con, "SELECT COUNT(*) FROM p WHERE cf_ente LIKE '%[%' OR cf_societa LIKE '%[%'") == 0
