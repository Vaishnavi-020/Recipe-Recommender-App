from time import time
from unittest.mock import patch

import pytest
from fastapi import HTTPException
from fastapi.security import OAuth2PasswordRequestForm

from app.auth.security import decode_access_token, hash_password, verify_password
from app.models import Recipe, UserLikedRecipes, Users
from app.schemas.auth_schema import UserCreate
from app.services import auth_services


@pytest.fixture
def signup_data():
    return UserCreate(
        username="chef",
        email="chef@example.com",
        password="Test-password-123!",
    )


@pytest.fixture
def registered_user(db, signup_data):
    user = Users(
        username=signup_data.username,
        email=signup_data.email,
        hashed_password=hash_password(signup_data.password),
    )
    db.add(user)
    db.commit()
    return user


def public_fields(user):
    return {"user_id": user.user_id, "username": user.username, "email": user.email}


def assert_auth_response(result, user, started, minutes):
    assert set(result) == {"access_token", "token_type", "user"}
    assert result["token_type"] == "bearer"
    assert result["user"] == public_fields(user)
    claims = decode_access_token(result["access_token"])
    assert claims["sub"] == str(user.user_id)
    assert int(started) + minutes * 60 <= claims["exp"] <= int(time()) + minutes * 60


def test_signup_stores_hashed_password_and_returns_token(db, signup_data, monkeypatch):
    monkeypatch.setattr(auth_services, "ACCESS_TOKEN_EXPIRE_MINUTES", 45)
    started = time()
    result = auth_services.signup_service(signup_data, db)

    user = db.query(Users).filter_by(email=signup_data.email).one()
    assert user.username == signup_data.username
    assert user.hashed_password != signup_data.password
    assert verify_password(signup_data.password, user.hashed_password)
    assert_auth_response(result, user, started, minutes=45)


def test_signup_duplicate_email_preserves_account(db, registered_user, signup_data):
    original_hash = registered_user.hashed_password
    duplicate = UserCreate(username="other", email=signup_data.email, password="different")

    with pytest.raises(HTTPException) as error:
        auth_services.signup_service(duplicate, db)

    assert error.value.status_code == 409
    assert error.value.detail == "User with this email already exists"
    user = db.query(Users).filter_by(email=signup_data.email).one()
    assert user.username == signup_data.username
    assert user.hashed_password == original_hash


def test_signup_rolls_back_if_token_creation_fails(db, signup_data):
    with patch.object(auth_services, "create_access_token", side_effect=RuntimeError("token failure")):
        with pytest.raises(RuntimeError, match="token failure"):
            auth_services.signup_service(signup_data, db)

    assert db.query(Users).filter_by(email=signup_data.email).first() is None
    result = auth_services.signup_service(signup_data, db)
    assert result["user"]["email"] == signup_data.email


def test_login_with_email_returns_token(db, registered_user, signup_data):
    form = OAuth2PasswordRequestForm(username=signup_data.email, password=signup_data.password)
    started = time()
    result = auth_services.login_service(form, db)

    assert_auth_response(result, registered_user, started, minutes=30)


@pytest.mark.parametrize(
    "identifier, password",
    [
        ("missing@example.com", None),
        ("chef", None),
        ("chef@example.com", "wrong-password"),
        ("chef@example.com", ""),
    ],
    ids=["unknown-email", "username-instead-of-email", "wrong-password", "empty-password"],
)
def test_login_rejects_invalid_credentials(db, registered_user, signup_data, identifier, password):
    form = OAuth2PasswordRequestForm(
        username=identifier,
        password=signup_data.password if password is None else password,
    )
    with pytest.raises(HTTPException) as error:
        auth_services.login_service(form, db)

    assert error.value.status_code == 401
    assert error.value.detail == "Email and Password does not match"


def test_profile_without_likes(registered_user):
    assert auth_services.get_profile_service(registered_user) == {
        **public_fields(registered_user),
        "liked_recipes": [],
    }


def test_profile_includes_only_liked_recipes(db, registered_user):
    expected = [
        {"recipe_id": 1, "recipe_title": "Soup", "cuisine": "French"},
        {"recipe_id": 2, "recipe_title": "Dal", "cuisine": "Indian"},
    ]
    for fields in expected:
        db.add(UserLikedRecipes(users=registered_user, recipe=Recipe(**fields)))
    db.add(Recipe(recipe_id=3, recipe_title="Salad", cuisine="Greek"))
    db.flush()
    db.expire(registered_user, ["liked_recipes"])

    profile = auth_services.get_profile_service(registered_user)
    profile["liked_recipes"].sort(key=lambda item: item["recipe_id"])
    assert profile == {**public_fields(registered_user), "liked_recipes": expected}


def test_profile_isolates_liked_recipes_between_users(db, registered_user):
    other_user = Users(
        username="other",
        email="other@example.com",
        hashed_password=hash_password("Other-password-123!"),
    )
    soup = {"recipe_id": 1, "recipe_title": "Soup", "cuisine": "French"}
    dal = {"recipe_id": 2, "recipe_title": "Dal", "cuisine": "Indian"}
    db.add_all([
        UserLikedRecipes(users=registered_user, recipe=Recipe(**soup)),
        UserLikedRecipes(users=other_user, recipe=Recipe(**dal)),
    ])
    db.flush()
    # Reload both collections from the database to exercise the user_id relationship.
    db.expire(registered_user, ["liked_recipes"])
    db.expire(other_user, ["liked_recipes"])

    assert auth_services.get_profile_service(registered_user)["liked_recipes"] == [soup]
    assert auth_services.get_profile_service(other_user)["liked_recipes"] == [dal]
