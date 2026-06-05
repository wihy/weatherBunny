"""initial: devices + subscriptions (incl. tz)

Revision ID: 0001
Revises:
Create Date: 2026-06-05
"""
import sqlalchemy as sa
from alembic import op

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "devices",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("device_id", sa.String(64), nullable=False, unique=True),
        sa.Column("platform", sa.String(16), nullable=False),
        sa.Column("push_token", sa.String(256), nullable=False),
        sa.Column("city", sa.String(64), nullable=False),
        sa.Column("push_hour_local", sa.Integer(), nullable=False, server_default="8"),
        sa.Column("tz", sa.String(64), nullable=False, server_default="UTC"),
    )
    op.create_index("ix_devices_device_id", "devices", ["device_id"])
    op.create_table(
        "subscriptions",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("device_id", sa.String(64), nullable=False),
        sa.Column("city", sa.String(64), nullable=False),
        sa.UniqueConstraint("device_id", "city", name="uq_device_city"),
    )
    op.create_index("ix_subscriptions_device_id", "subscriptions", ["device_id"])


def downgrade() -> None:
    op.drop_index("ix_subscriptions_device_id", table_name="subscriptions")
    op.drop_table("subscriptions")
    op.drop_index("ix_devices_device_id", table_name="devices")
    op.drop_table("devices")
