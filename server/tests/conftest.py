import os
import pathlib
import sys

import pytest

# The default app uses a file-backed sqlite DB; tests must not touch disk.
os.environ.setdefault("DATABASE_URL", "sqlite://")

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from fastapi.testclient import TestClient  # noqa: E402

from app.cache import InMemoryCache  # noqa: E402
from app.db import memory_session_factory  # noqa: E402
from app.main import create_app  # noqa: E402
from app.providers.fake import FakeProvider  # noqa: E402


@pytest.fixture
def client():
    app = create_app(provider=FakeProvider(), cache=InMemoryCache(),
                     session_factory=memory_session_factory(), rate_limiter=None)
    return TestClient(app)
