from datetime import timedelta

import pytest

from app.auth.security import create_access_token
from app.models import Recipe, UserLikedRecipes, Users


def auth_headers(user_id, expires_delta=None):
    token = create_access_token({"sub": str(user_id)}, expires_delta=expires_delta)
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture
def headers(db):
    db.add_all([
        Users(user_id=11, username="chef", email="chef@example.com", hashed_password="unused"),
        Users(user_id=22, username="cook", email="cook@example.com", hashed_password="unused"),
        Recipe(recipe_id=101, recipe_title="Soup", cuisine="French"),
    ])
    db.commit()
    return auth_headers(11)


@pytest.fixture(params=[("PUT", "like"), ("DELETE", "dislike")], ids=["like", "dislike"])
def endpoint(request):
    return request.param


def owners(db):
    return sorted(link.user_id for link in db.query(UserLikedRecipes).filter_by(recipe_id=101))


def test_like_twice_creates_one_like(client, db, headers):
    for _ in range(2):
        response = client.put("/recipe/101/like", headers=headers)
        assert response.status_code == 200
        assert response.json() == {"recipe_id": 101, "liked": True}
        assert owners(db) == [11]


@pytest.mark.parametrize("already_liked", [True, False])
def test_dislike_is_idempotent(client, db, headers, already_liked):
    if already_liked:
        db.add(UserLikedRecipes(user_id=11, recipe_id=101))
        db.commit()

    for _ in range(2):
        response = client.delete("/recipe/101/dislike", headers=headers)
        assert response.status_code == 200
        assert response.json() == {"recipe_id": 101, "liked": False}
        assert owners(db) == []


def test_like_and_dislike_use_token_owner_despite_supplied_user_id(client, db, headers):
    other_headers = auth_headers(22)
    response = client.put("/recipe/101/like?user_id=22", headers=headers, json={"user_id": 22})
    assert response.status_code == 200
    assert owners(db) == [11]

    assert client.put("/recipe/101/like", headers=other_headers).status_code == 200
    assert owners(db) == [11, 22]

    response = client.delete("/recipe/101/dislike?user_id=22", headers=headers)
    assert response.status_code == 200
    assert response.json() == {"recipe_id": 101, "liked": False}
    assert owners(db) == [22]

    for token_headers, expected_ids in [(headers, []), (other_headers, [101])]:
        profile = client.get("/user/profile", headers=token_headers)
        assert profile.status_code == 200
        assert [item["recipe_id"] for item in profile.json()["liked_recipes"]] == expected_ids


@pytest.mark.parametrize("case", ["missing", "wrong-scheme", "malformed", "expired", "unknown-user"])
def test_unauthorized_requests_leave_likes_unchanged(client, db, headers, endpoint, case):
    method, action = endpoint
    if method == "DELETE":
        db.add(UserLikedRecipes(user_id=11, recipe_id=101))
        db.commit()
    before = owners(db)
    invalid_headers = {
        "missing": {},
        "wrong-scheme": {"Authorization": "Basic abc"},
        "malformed": {"Authorization": "Bearer invalid"},
        "expired": auth_headers(11, timedelta(minutes=-1)),
        "unknown-user": auth_headers(999),
    }
    response = client.request(method, f"/recipe/101/{action}", headers=invalid_headers[case])
    if case == "unknown-user":
        assert response.status_code == 404
        assert response.json() == {"detail": "No user found"}
    else:
        assert response.status_code == 401
    assert owners(db) == before


@pytest.mark.parametrize("recipe_id", [-1, 0, 99999, 2**63 - 1])
def test_missing_recipe(client, headers, endpoint, recipe_id):
    method, action = endpoint
    response = client.request(method, f"/recipe/{recipe_id}/{action}", headers=headers)
    assert response.status_code == 404
    assert response.json() == {"detail": "Recipe not found"}


@pytest.mark.parametrize("recipe_id", ["abc", "1.5"])
def test_invalid_recipe_id(client, headers, endpoint, recipe_id):
    method, action = endpoint
    response = client.request(method, f"/recipe/{recipe_id}/{action}", headers=headers)
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"] == ["path", "recipe_id"]


@pytest.mark.parametrize("method,action", [("DELETE", "like"), ("PUT", "dislike")])
def test_wrong_http_method(client, headers, method, action):
    response = client.request(method, f"/recipe/101/{action}", headers=headers)
    assert response.status_code == 405
