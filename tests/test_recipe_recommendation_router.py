import pytest

from app.models.recipe import Recipe


RECOMMEND = "/recipes/recommend"
INSTRUCTIONS = "/recipes/instructions"


def test_recommendations_with_duplicates_and_unknown_ids(client, recipes):
    onion, tomato = recipes["onion"], recipes["tomato"]
    response = client.post(
        RECOMMEND, json={"ingredient_ids": [tomato, onion, tomato, -1]}
    )

    assert response.status_code == 200
    body = response.json()
    assert sorted(body["selected_ingredient_ids"]) == sorted([onion, tomato, -1])
    assert body["page"] == 1
    assert body["page_size"] == 10
    assert body["total_recipes"] == 5
    assert body["total_pages"] == 1
    assert [row["recipe_id"] for row in body["results"]] == [4, 5, 2, 1, 3]
    assert body["results"][0]["can_make_now"] is True
    assert body["results"][3] == {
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


def test_maximum_selection_without_matches(client, recipes):
    ids = list(range(-100, 0))
    response = client.post(RECOMMEND, json={"ingredient_ids": ids})
    assert response.status_code == 200
    body = response.json()
    assert sorted(body.pop("selected_ingredient_ids")) == ids
    assert body == {
        "total_recipes": 0,
        "total_pages": 0,
        "page": 1,
        "page_size": 10,
        "results": [],
    }


@pytest.mark.parametrize("page, size, expected", [
    (1, 10, [4, 5, 2, 1]),
    (2, 1, [5]),
    (2, 3, [1]),
    (3, 3, []),
])
def test_pagination(client, recipes, page, size, expected):
    response = client.post(
        RECOMMEND,
        params={"page": page, "page_size": size},
        json={"ingredient_ids": [recipes["tomato"]]},
    )
    assert response.status_code == 200
    body = response.json()
    assert body["page"] == page
    assert body["page_size"] == size
    assert [row["recipe_id"] for row in body["results"]] == expected
    if expected:
        assert body["total_recipes"] == 4
        assert body["total_pages"] == (4 + size - 1) // size


@pytest.mark.parametrize("payload, location", [
    (None, ["body"]),
    ([1], ["body"]),
    ({}, ["body", "ingredient_ids"]),
    ({"ingredient_ids": None}, ["body", "ingredient_ids"]),
    ({"ingredient_ids": 1}, ["body", "ingredient_ids"]),
    ({"ingredient_ids": "1,2"}, ["body", "ingredient_ids"]),
    # Schema length checks run before the router can deduplicate IDs.
    ({"ingredient_ids": []}, ["body", "ingredient_ids"]),
    ({"ingredient_ids": [1] * 101}, ["body", "ingredient_ids"]),
    ({"ingredient_ids": [1, "bad"]}, ["body", "ingredient_ids", 1]),
    ({"ingredient_ids": [None]}, ["body", "ingredient_ids", 0]),
    ({"ingredient_ids": [1.5]}, ["body", "ingredient_ids", 0]),
])
def test_invalid_request_body(client, payload, location):
    response = client.post(RECOMMEND, json=payload)
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"] == location


def test_malformed_json(client):
    response = client.post(
        RECOMMEND, content='{"ingredient_ids":', headers={"Content-Type": "application/json"}
    )
    assert response.status_code == 422
    assert response.json()["detail"][0]["type"] == "json_invalid"


@pytest.mark.parametrize("field, value", [
    ("page", 0), ("page", -1), ("page", "abc"), ("page", "1.5"), ("page", ""),
    ("page_size", 0), ("page_size", -1), ("page_size", 11),
    ("page_size", "abc"), ("page_size", "1.5"), ("page_size", ""),
])
def test_invalid_pagination(client, field, value):
    response = client.post(
        RECOMMEND, params={field: value}, json={"ingredient_ids": [1]}
    )
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"] == ["query", field]


@pytest.mark.parametrize("cuisine, instructions, minutes", [
    ("Indian", "Rinse lentils. Simmer until soft.", 30),
    (None, "Simmer until soft.", 30),
    ("Indian", None, 30),
    ("Indian", "Simmer until soft.", None),
    (None, None, None),
])
def test_recipe_instructions(client, db, cuisine, instructions, minutes):
    db.add(Recipe(
        recipe_id=42,
        recipe_title="Dal",
        cuisine=cuisine,
        instructions=instructions,
        total_time_minutes=minutes,
    ))
    db.flush()
    response = client.get(INSTRUCTIONS, params={"recipe_id": 42})
    assert response.status_code == 200
    assert response.json() == {
        "recipe_id": 42,
        "recipe_title": "Dal",
        "cuisine": cuisine,
        "instructions": instructions,
        "total_time": minutes,
    }


@pytest.mark.parametrize("recipe_id", [-1, 0, 99999])
def test_recipe_not_found(client, recipe_id):
    response = client.get(INSTRUCTIONS, params={"recipe_id": recipe_id})
    assert response.status_code == 404
    assert response.json() == {"detail": "Recipe not found"}


@pytest.mark.parametrize("params", [
    {}, {"recipe_id": ""}, {"recipe_id": "abc"}, {"recipe_id": "1.5"},
])
def test_invalid_recipe_id(client, params):
    response = client.get(INSTRUCTIONS, params=params)
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"] == ["query", "recipe_id"]


def test_wrong_http_methods(client):
    assert client.get(RECOMMEND).status_code == 405
    assert client.post(INSTRUCTIONS).status_code == 405
