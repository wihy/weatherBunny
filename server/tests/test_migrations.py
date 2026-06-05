from pathlib import Path

import sqlalchemy as sa
from alembic import command
from alembic.config import Config

SERVER_DIR = Path(__file__).resolve().parents[1]


def _cfg(tmp_path):
    cfg = Config()
    cfg.set_main_option("script_location", str(SERVER_DIR / "migrations"))
    cfg.set_main_option("sqlalchemy.url", f"sqlite:///{tmp_path / 'mig.db'}")
    return cfg


def _tables(cfg):
    engine = sa.create_engine(cfg.get_main_option("sqlalchemy.url"))
    return set(sa.inspect(engine).get_table_names())


def test_upgrade_head_creates_tables(tmp_path, monkeypatch):
    monkeypatch.delenv("DATABASE_URL", raising=False)
    cfg = _cfg(tmp_path)
    command.upgrade(cfg, "head")
    assert {"devices", "subscriptions"} <= _tables(cfg)


def test_downgrade_base_drops_tables(tmp_path, monkeypatch):
    monkeypatch.delenv("DATABASE_URL", raising=False)
    cfg = _cfg(tmp_path)
    command.upgrade(cfg, "head")
    command.downgrade(cfg, "base")
    tables = _tables(cfg)
    assert "devices" not in tables
    assert "subscriptions" not in tables
