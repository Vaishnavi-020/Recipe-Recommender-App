import pytest
from fastapi import HTTPException

from app.models.recipe import Recipe
from app.services.recipe_instruction import get_instructions_service


def test_instructions_selects_by_id_when_titles_match(db):
    db.add_all([
        Recipe(recipe_id=1, recipe_title="Soup", instructions="Boil lentils."),
        Recipe(
            recipe_id=2,
            recipe_title="Soup",
            cuisine="French",
            instructions="Simmer onions.",
            total_time_minutes=35,
            ingredient_count=4,
            url="https://example.com/soup",
        ),
    ])
    db.flush()

    assert get_instructions_service(2, db) == {
        "recipe_id": 2,
        "recipe_title": "Soup",
        "cuisine": "French",
        "instructions": "Simmer onions.",
        "total_time": 35,
    }


@pytest.mark.parametrize("cuisine, instructions, minutes", [
    pytest.param(None, "Mix well.", 5, id="missing-cuisine"),
    pytest.param("Indian", None, 5, id="missing-instructions"),
    pytest.param("Indian", "Mix well.", None, id="missing-time"),
    pytest.param(None, None, None, id="all-optional-fields-null"),
    pytest.param("Indian", "", 5, id="empty-instructions"),
    pytest.param("Indian", "Serve immediately.", 0, id="zero-minutes"),
    pytest.param("Indian", "1. Add ? tsp salt.\n2. Saut? at 180?C.", 10, id="multiline-unicode"),
])
def test_instructions_preserves_stored_values(db, cuisine, instructions, minutes):
    db.add(Recipe(
        recipe_id=42,
        recipe_title="Dal",
        cuisine=cuisine,
        instructions=instructions,
        total_time_minutes=minutes,
    ))
    db.flush()

    assert get_instructions_service(42, db) == {
        "recipe_id": 42,
        "recipe_title": "Dal",
        "cuisine": cuisine,
        "instructions": instructions,
        "total_time": minutes,
    }


@pytest.mark.parametrize("recipe_id", [-1, 0, 99999, 2**63 - 1])
def test_missing_recipe_raises_404_even_when_other_recipes_exist(db, recipe_id):
    db.add(Recipe(recipe_id=1, recipe_title="Soup"))
    db.flush()

    with pytest.raises(HTTPException) as error:
        get_instructions_service(recipe_id, db)

    assert error.value.status_code == 404
    assert error.value.detail == "Recipe not found"
