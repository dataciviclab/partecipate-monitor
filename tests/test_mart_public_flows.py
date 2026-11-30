"""Contratto di mart_public_flows (vedi docs/intelligence/MART_CONTRACTS.md).

I numeri attesi sono misurati sui dati MEF pubblicati al 2026-11-30.
Gli importi non sono sommabili tra tipi né tra colonne: i test lo assumono esplicitamente.
"""

from pathlib import Path

import duckdb
import pytest

ROOT = Path(__file__).parents[1]
MART = ROOT / "out/data/mart/mef_partecipazioni/mart_public_flows.parquet"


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
    assert val(con, "SELECT COUNT(*) FROM p") == 58050
    assert val(con, """
        SELECT COUNT(*) FROM (SELECT DISTINCT cf_ente, cf_societa, anno, tipo_flusso FROM p)
    """) == 58050


def test_tassonomia_chiusa(con):
    assert val(con, "SELECT COUNT(*) FROM p WHERE tipo_flusso IS NULL") == 0
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE tipo_flusso NOT IN (
            'corrispettivo_servizio', 'onere_non_classificato', 'servizio_oneri_non_riportati'
        )
    """) == 0


def test_classi_2023(con):
    attesi = {
        "corrispettivo_servizio": 2313,
        "onere_non_classificato": 3076,
        "servizio_oneri_non_riportati": 9465,
    }
    for tipo, atteso in attesi.items():
        assert val(con, f"SELECT COUNT(*) FROM p WHERE anno = 2023 AND tipo_flusso = '{tipo}'") == atteso


def test_somme_2023(con):
    assert val(con, "SELECT SUM(importo_impegnato) FROM p WHERE anno = 2023") == 21453964813
    assert val(con, "SELECT SUM(importo_servizio) FROM p WHERE anno = 2023") == 14407208039


def test_corrispettivo_coerente(con):
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE tipo_flusso = 'corrispettivo_servizio'
          AND importo_impegnato <> importo_servizio
    """) == 0


def test_importi_dove_previsto(con):
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE tipo_flusso = 'servizio_oneri_non_riportati'
          AND importo_impegnato IS NOT NULL
    """) == 0
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE stato_oneri = 'observed' AND importo_impegnato IS NULL
    """) == 0


def test_ogni_riga_ha_un_importo(con):
    assert val(con, """
        SELECT COUNT(*) FROM p
        WHERE importo_impegnato IS NULL AND importo_servizio IS NULL
    """) == 0
