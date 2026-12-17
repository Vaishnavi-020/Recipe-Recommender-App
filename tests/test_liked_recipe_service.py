import pytest
from fastapi import HTTPException
from sqlalchemy.exc import IntegrityError

from app.models import Recipe, UserLikedRecipes, Users
from app.services.liked_recipe_service import like_recipe_service, unlike_recipe_service


@pytest.fixture
def likes_db(db):
    db.add_all([
        Users(user_id=11, username="chef", email="chef@example.com", hashed_password="unused"),
        Users(user_id=22, username="cook", email="cook@example.com", hashed_password="unused"),
        Recipe(recipe_id=101, recipe_title="Soup"),
        Recipe(recipe_id=102, recipe_title="Soup"),
    ])
    db.commit()
    return db


def stored_likes(db):
    return sorted(db.query(UserLikedRecipes.user_id, UserLikedRecipes.recipe_id).all())


def test_like_creates_link_with_timestamp(likes_db):
    result = like_recipe_service(user_id=11, recipe_id=101, db=likes_db)

    assert result == {"recipe_id": 101, "liked": True}
    link = likes_db.query(UserLikedRecipes).one()
    assert (link.user_id, link.recipe_id) == (11, 101)
    assert link.created_at is not None


def test_repeated_like_keeps_one_link(likes_db):
    for _ in range(2):
        result = like_recipe_service(user_id=11, recipe_id=101, db=likes_db)
        assert result == {"recipe_id": 101, "liked": True}

    assert stored_likes(likes_db) == [(11, 101)]


def test_unlike_only_removes_requested_users_link_to_one_recipe(likes_db):
    for user_id, recipe_id in [(11, 101), (11, 102), (22, 101)]:
        like_recipe_service(user_id=user_id, recipe_id=recipe_id, db=likes_db)
    assert stored_likes(likes_db) == [(11, 101), (11, 102), (22, 101)]

    result = unlike_recipe_service(recipe_id=101, user_id=11, db=likes_db)

    assert result == {"recipe_id": 101, "liked": False}
    assert stored_likes(likes_db) == [(11, 102), (22, 101)]
    assert likes_db.get(Recipe, 101) is not None
    assert likes_db.get(Users, 11) is not None


def test_unlike_never_liked_recipe_preserves_other_users_like(likes_db):
    likes_db.add(UserLikedRecipes(user_id=22, recipe_id=101))
    likes_db.flush()

    result = unlike_recipe_service(recipe_id=101, user_id=11, db=likes_db)

    assert result == {"recipe_id": 101, "liked": False}
    assert stored_likes(likes_db) == [(22, 101)]


def test_repeated_unlike_and_like_again(likes_db):
    likes_db.add(UserLikedRecipes(user_id=11, recipe_id=101))
    likes_db.flush()

    for _ in range(2):
        result = unlike_recipe_service(recipe_id=101, user_id=11, db=likes_db)
        assert result == {"recipe_id": 101, "liked": False}
        assert stored_likes(likes_db) == []

    like_recipe_service(user_id=11, recipe_id=101, db=likes_db)
    assert stored_likes(likes_db) == [(11, 101)]


@pytest.mark.parametrize("service", [like_recipe_service, unlike_recipe_service])
@pytest.mark.parametrize("recipe_id", [-1, 0, 99999, 2**63 - 1])
def test_missing_recipe_returns_404_without_changing_likes(likes_db, service, recipe_id):
    likes_db.add(UserLikedRecipes(user_id=11, recipe_id=101))
    likes_db.flush()

    with pytest.raises(HTTPException) as error:
        service(user_id=11, recipe_id=recipe_id, db=likes_db)

    assert error.value.status_code == 404
    assert error.value.detail == "Recipe not found"
    assert stored_likes(likes_db) == [(11, 101)]


def test_like_unknown_user_is_rejected_by_foreign_key(likes_db):
    with pytest.raises(IntegrityError):
        like_recipe_service(user_id=999, recipe_id=101, db=likes_db)
    likes_db.rollback()

    assert stored_likes(likes_db) == []


def test_unlike_unknown_user_leaves_existing_likes_intact(likes_db):
    likes_db.add(UserLikedRecipes(user_id=11, recipe_id=101))
    likes_db.flush()

    result = unlike_recipe_service(recipe_id=101, user_id=999, db=likes_db)

    assert result == {"recipe_id": 101, "liked": False}
    assert stored_likes(likes_db) == [(11, 101)]
