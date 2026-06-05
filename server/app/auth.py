import os
import time

import jwt

ALGORITHM = "HS256"


def _secret() -> str:
    return os.environ.get("JWT_SECRET", "dev-secret")


def mint_token(device_id: str, expires_in: int = 3600,
               secret: str | None = None, now: int | None = None) -> str:
    now = int(now if now is not None else time.time())
    payload = {"sub": device_id, "iat": now, "exp": now + expires_in}
    return jwt.encode(payload, secret or _secret(), algorithm=ALGORITHM)


def device_from_token(token: str, secret: str | None = None) -> str:
    payload = jwt.decode(token, secret or _secret(), algorithms=[ALGORITHM])
    return str(payload["sub"])
