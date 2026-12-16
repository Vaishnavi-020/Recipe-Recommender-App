from datetime import timedelta

import pytest
from fastapi.exceptions import ResponseValidationError

from app.auth.security import create_access_token
from app.models import Recipe, UserLikedRecipes

SIGNUP = "/user/signup"
LOGIN = "/user/login"
PROFILE = "/user/profile"


@pytest.fixture
def account():
    return {"username": "chef", "email": "chef@example.com", "password": "Test-pass-123!"}


def bearer(token):
    return {"Authorization": f"Bearer {token}"}


def signup(client, account):
    response = client.post(SIGNUP, json=account)
    assert response.status_code == 200
    return response.json()


@pytest.fixture
def registered(client, account):
    return signup(client, account)


def assert_token_response(body, user):
    assert set(body) == {"user", "token_type", "access_token"}
    assert body["token_type"] == "bearer"
    assert body["access_token"]
    assert body["user"] == user


def test_signup_returns_public_user_and_working_token(client, account, registered):
    user_id = registered["user"]["user_id"]
    assert isinstance(user_id, int)
    user = {"user_id": user_id, "username": account["username"], "email": account["email"]}
    assert_token_response(registered, user)
    response = client.get(PROFILE, headers=bearer(registered["access_token"]))
    assert response.status_code == 200
    assert response.json() == {**user, "liked_recipes": []}


def test_signup_duplicate_email(client, account, registered):
    response = client.post(SIGNUP, json={**account, "username": "another"})
    assert response.status_code == 409
    assert response.json() == {"detail": "User with this email already exists"}


@pytest.mark.parametrize("field", ["username", "email", "password"])
@pytest.mark.parametrize("case", ["missing", "null"])
def test_signup_requires_fields(client, account, field, case):
    if case == "missing":
        del account[field]
    else:
        account[field] = None
    response = client.post(SIGNUP, json=account)
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"] == ["body", field]


@pytest.mark.parametrize("email", ["", "invalid", "chef@"])
def test_signup_invalid_email(client, account, email):
    response = client.post(SIGNUP, json={**account, "email": email})
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"] == ["body", "email"]


def test_signup_requires_json(client, account):
    assert client.post(SIGNUP, data=account).status_code == 422


def test_login_with_email_as_username_returns_working_token(client, account, registered):
    form = {"username": account["email"], "password": account["password"]}
    response = client.post(LOGIN, data=form)
    assert response.status_code == 200
    assert_token_response(response.json(), registered["user"])
    profile = client.get(PROFILE, headers=bearer(response.json()["access_token"]))
    assert profile.status_code == 200
    assert profile.json() == {**registered["user"], "liked_recipes": []}


@pytest.mark.parametrize("field,value", [
    ("username", "unknown@example.com"),
    ("username", "chef"),
    ("password", "incorrect"),
])
def test_login_invalid_credentials(client, account, registered, field, value):
    form = {"username": account["email"], "password": account["password"]}
    form[field] = value
    response = client.post(LOGIN, data=form)
    assert response.status_code == 401
    assert response.json() == {"detail": "Email and Password does not match"}


@pytest.mark.parametrize("form", [
    {},
    {"username": "chef@example.com"},
    {"password": "password"},
    {"email": "chef@example.com", "password": "password"},
    {"username": "chef@example.com", "password": "password", "grant_type": "other"},
])
def test_login_invalid_form(client, form):
    assert client.post(LOGIN, data=form).status_code == 422


def test_login_rejects_json(client, account):
    form = {"username": account["email"], "password": account["password"]}
    assert client.post(LOGIN, json=form).status_code == 422


@pytest.mark.parametrize("headers", [{}, {"Authorization": "Basic abc"}])
def test_profile_requires_bearer_auth(client, headers):
    response = client.get(PROFILE, headers=headers)
    assert response.status_code == 401
    assert response.headers["www-authenticate"] == "Bearer"


@pytest.mark.parametrize("case", ["malformed", "expired", "invalid-signature"])
def test_profile_invalid_token(client, case):
    token = "malformed"
    if case == "expired":
        token = create_access_token({"sub": "1"}, expires_delta=timedelta(minutes=-1))
    elif case == "invalid-signature":
        payload, signature = create_access_token({"sub": "1"}).rsplit(".", 1)
        token = payload + "." + ("A" if signature[0] != "A" else "B") + signature[1:]
    response = client.get(PROFILE, headers=bearer(token))
    assert response.status_code == 401
    assert response.json() == {"detail": "Invalid or expired token"}


@pytest.mark.parametrize("claims", [
    {},
    {"sub": ""},
    pytest.param({"sub": "abc"}, marks=pytest.mark.xfail(
        raises=ValueError, strict=True, reason="get_current_user converts sub without validation"
    )),
])
def test_profile_invalid_subject(client, claims):
    response = client.get(PROFILE, headers=bearer(create_access_token(claims)))
    assert response.status_code == 401


def test_profile_nonexistent_user(client):
    response = client.get(PROFILE, headers=bearer(create_access_token({"sub": "-1"})))
    assert response.status_code == 404
    assert response.json() == {"detail": "No user found"}


def test_profile_only_returns_token_owners_likes(client, db, registered, account):
    other = signup(client, {**account, "username": "second", "email": "second@example.com"})
    soup = {"recipe_id": 1, "recipe_title": "Soup", "cuisine": "French"}
    dal = {"recipe_id": 2, "recipe_title": "Dal", "cuisine": "Indian"}
    for owner, recipe in [(registered, soup), (other, dal)]:
        db.add(UserLikedRecipes(user_id=owner["user"]["user_id"], recipe=Recipe(**recipe)))
    db.commit()

    for owner, recipe, outsider in [(registered, soup, other), (other, dal, registered)]:
        response = client.get(
            PROFILE,
            headers=bearer(owner["access_token"]),
            params={"user_id": outsider["user"]["user_id"]},
        )
        assert response.status_code == 200
        assert response.json() == {**owner["user"], "liked_recipes": [recipe]}


@pytest.mark.xfail(
    raises=ResponseValidationError, strict=True,
    reason="Recipe.cuisine is nullable but LikedRecipes.cuisine requires a string",
)
def test_profile_liked_recipe_without_cuisine(client, db, registered):
    recipe = {"recipe_id": 1, "recipe_title": "Soup", "cuisine": None}
    db.add(UserLikedRecipes(user_id=registered["user"]["user_id"], recipe=Recipe(**recipe)))
    db.commit()
    response = client.get(PROFILE, headers=bearer(registered["access_token"]))
    assert response.status_code == 200
    assert response.json()["liked_recipes"] == [recipe]
