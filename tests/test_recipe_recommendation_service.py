from unittest.mock import Mock

import pytest
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.models.recipe import Recipe
from app.models.recipe_ingredients import RecipeIngredient
from app.services.recipe_recommendation import RECOMMEND_QUERY, recommend_recipes


@pytest.fixture
def recipes(db, seed_ingredients):
    # The production materialized view is outside Base.metadata.
    db.execute(text("""
        CREATE TEMP TABLE ingredient_statistics (
            ingredient_id BIGINT PRIMARY KEY,
            idf_weight NUMERIC NOT NULL
        ) ON COMMIT DROP
    """))
    db.execute(
        text("INSERT INTO ingredient_statistics VALUES (:id, :weight)"),
        [
            {"id": ingredient_id, "weight": 3 if name == "tomato" else 1}
            for name, ingredient_id in seed_ingredients.items()
        ],
    )
    for recipe_id, title, names in [
        (1, "Soup", ["tomato", "onion", "potato", "garlic"]),
        (2, "Salad", ["tomato", "onion"]),
        (3, "Roast", ["onion", "potato"]),
        (4, "Dip", ["tomato", "onion"]),
        (5, "Dip", ["tomato", "onion"]),
        (6, "Mash", ["potato"]),
    ]:
        db.add(Recipe(
            recipe_id=recipe_id,
            recipe_title=title,
            recipe_ingredients=[
                RecipeIngredient(
                    ingredient_id=seed_ingredients[name],
                    raw_ingredient_name=name,
                )
                for name in names
            ],
        ))
    db.flush()
    return seed_ingredients


def test_weighted_matches_and_ranking(db, recipes):
    result = recommend_recipes(db, [recipes["tomato"], recipes["onion"]])

    assert result["total_recipes"] == 5
    assert result["page"] == 1
    assert result["page_size"] == 10
    assert result["total_pages"] == 1
    rows = result["results"]
    assert [row["recipe_id"] for row in rows] == [4, 5, 2, 1, 3]
    assert rows[0] == {
        "recipe_id": 4,
        "recipe_name": "Dip",
        "match_percentage": 100.0,
        "matched_ingredients": ["onion", "tomato"],
        "missing_ingredients": [],
        "matched_count": 2,
        "missing_count": 0,
        "total_ingredients": 2,
        "can_make_now": True,
    }
    # Soup and Roast both match half their ingredients, with different weights.
    assert rows[3] == {
        "recipe_id": 1,
        "recipe_name": "Soup",
        "match_percentage": 66.67,
        "matched_ingredients": ["onion", "tomato"],
        "missing_ingredients": ["garlic", "potato"],
        "matched_count": 2,
        "missing_count": 2,
        "total_ingredients": 4,
        "can_make_now": False,
    }
    assert isinstance(rows[3]["match_percentage"], float)
    assert rows[4]["match_percentage"] == 50.0


@pytest.mark.parametrize("page, size, pages, expected", [
    (1, 2, 3, [4, 5]),
    (2, 2, 3, [2, 1]),
    (3, 2, 3, [3]),
    (5, 1, 5, [3]),
])
def test_pagination(db, recipes, page, size, pages, expected):
    ids = [recipes["onion"], recipes["tomato"]]
    result = recommend_recipes(db, ids, page=page, page_size=size)

    assert result["total_recipes"] == 5
    assert result["total_pages"] == pages
    assert result["page"] == page
    assert result["page_size"] == size
    assert [row["recipe_id"] for row in result["results"]] == expected


def test_page_beyond_last_result(db, recipes):
    result = recommend_recipes(db, [recipes["tomato"]], page=2)
    assert result["results"] == []
    assert result["page"] == 2


def test_unknown_ingredient(db, recipes):
    assert recommend_recipes(db, [-1]) == {
        "total_recipes": 0,
        "page": 1,
        "page_size": 10,
        "total_pages": 0,
        "results": [],
    }


def test_sorted_unique_ids_and_offset():
    db = Mock(spec=Session)
    db.execute.return_value.mappings.return_value.all.return_value = []
    recommend_recipes(db, [9, 2, 9, 2], page=3, page_size=4)
    db.execute.assert_called_once_with(
        RECOMMEND_QUERY, {"ingredient_ids": [2, 9], "page_size": 4, "offset": 8}
    )


def test_empty_selection_skips_query():
    db = Mock(spec=Session)
    assert recommend_recipes(db, [], page=3, page_size=7) == {
        "total_recipes": 0,
        "page": 3,
        "page_size": 7,
        "total_pages": 0,
        "results": [],
    }
    db.execute.assert_not_called()


@pytest.mark.parametrize("page", [0, -1])
def test_invalid_page_even_with_empty_selection(page):
    with pytest.raises(ValueError, match="Page must be greater than or equal to 1"):
        recommend_recipes(Mock(spec=Session), [], page=page)


@pytest.mark.parametrize("size", [-1, 0, 11])
def test_invalid_page_size(size):
    with pytest.raises(ValueError, match="Page size must be between 1 and 10"):
        recommend_recipes(Mock(spec=Session), [1], page_size=size)
