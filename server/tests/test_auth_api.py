from app.auth import mint_token

REGISTER_BODY = {
    "device_id": "dev-1",
    "platform": "ios",
    "push_token": "apns-token-abc",
    "city": "Beijing",
    "push_hour_local": 8,
    "tz": "Asia/Shanghai",
}

SUB_BODY = {"device_id": "dev-1", "city": "Beijing"}


def _headers(device_id="dev-1", **kwargs):
    return {"Authorization": f"Bearer {mint_token(device_id, **kwargs)}"}


def test_push_register_ok(client):
    resp = client.post("/v1/push/register", json=REGISTER_BODY, headers=_headers())
    assert resp.status_code == 201
    assert resp.json() == {"ok": True}


def test_push_register_missing_token_401(client):
    resp = client.post("/v1/push/register", json=REGISTER_BODY)
    assert resp.status_code == 401


def test_push_register_expired_token_401(client):
    resp = client.post("/v1/push/register", json=REGISTER_BODY,
                       headers=_headers(expires_in=-10))
    assert resp.status_code == 401


def test_push_register_tampered_token_401(client):
    token = mint_token("dev-1")
    tampered = token[:-3] + ("AAA" if not token.endswith("AAA") else "BBB")
    resp = client.post("/v1/push/register", json=REGISTER_BODY,
                       headers={"Authorization": f"Bearer {tampered}"})
    assert resp.status_code == 401


def test_push_register_subject_mismatch_403(client):
    resp = client.post("/v1/push/register", json=REGISTER_BODY,
                       headers=_headers("someone-else"))
    assert resp.status_code == 403


def test_subscribe_ok(client):
    resp = client.post("/v1/subscriptions", json=SUB_BODY, headers=_headers())
    assert resp.status_code == 201


def test_subscribe_duplicate_409(client):
    client.post("/v1/subscriptions", json=SUB_BODY, headers=_headers())
    resp = client.post("/v1/subscriptions", json=SUB_BODY, headers=_headers())
    assert resp.status_code == 409


def test_list_subscriptions(client):
    client.post("/v1/subscriptions", json=SUB_BODY, headers=_headers())
    client.post("/v1/subscriptions",
                json={"device_id": "dev-1", "city": "Tokyo"}, headers=_headers())
    resp = client.get("/v1/subscriptions", params={"device_id": "dev-1"})
    assert resp.status_code == 200
    assert resp.json()["cities"] == ["Beijing", "Tokyo"]


def test_delete_subscription(client):
    client.post("/v1/subscriptions", json=SUB_BODY, headers=_headers())
    resp = client.delete("/v1/subscriptions",
                         params={"device_id": "dev-1", "city": "Beijing"})
    assert resp.status_code == 204
    resp = client.get("/v1/subscriptions", params={"device_id": "dev-1"})
    assert resp.json()["cities"] == []
