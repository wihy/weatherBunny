"""Decide which device registrations are due for a push at a given UTC time."""
from datetime import datetime, timezone
from zoneinfo import ZoneInfo


def build_push_batch_tz(registrations, now_utc: datetime) -> list:
    if now_utc.tzinfo is None:
        now_utc = now_utc.replace(tzinfo=timezone.utc)
    due = []
    for reg in registrations:
        try:
            local = now_utc.astimezone(ZoneInfo(reg.tz or "UTC"))
        except Exception:
            local = now_utc
        if local.hour == reg.push_hour_local:
            due.append(reg)
    return due
