from app.services.ingredient_search import search_ingredients
import pytest


def test_exact_canonical_match(db, seed_ingredients):

    results = search_ingredients(
        db=db,
        query="tomato"
    )

    assert len(results) == 1

    assert results[0] == {
        "ingredient_id": seed_ingredients["tomato"],
        "canonical_name": "tomato",
        "matched_name": "tomato",
        "match_type": "exact"
    }

def test_exact_alias_match(db, seed_ingredients):

    results = search_ingredients(
        db=db,
        query="besan"
    )

    assert len(results) == 1

    assert results[0]["ingredient_id"] == (
        seed_ingredients["gram_flour"]
    )

    assert results[0]["canonical_name"] == "gram flour"
    assert results[0]["matched_name"] == "besan"
    assert results[0]["match_type"] == "alias"


# tests-> func.lower(Ingredients.canonical_name).like("tom%")
def test_partial_canonical_match(db, seed_ingredients):

    results = search_ingredients(
        db=db,
        query="tom"
    )

    assert len(results) == 1
    assert results[0]["canonical_name"] == "tomato"
    assert results[0]["matched_name"] == "tomato"
    assert results[0]["match_type"] == "partial"

def test_partial_alias_match(db, seed_ingredients):

    results = search_ingredients(
        db=db,
        query="besa"
    )

    assert len(results) == 1
    assert results[0]["canonical_name"] == "gram flour"
    assert results[0]["matched_name"] == "besan"
    assert results[0]["match_type"] == "partial_alias"


# tests-> query = query.strip().lower()
@pytest.mark.parametrize(
    "query",
    [
        "tomato",
        "TOMATO",
        "Tomato",
        "ToMaTo",
        " tomato",
        "tomato ",
        "  tomato  ",
        "\ttomato\n"
    ]
)
def test_query_normalization(
    db,
    seed_ingredients,
    query
):

    results = search_ingredients(
        db=db,
        query=query
    )

    assert len(results) == 1
    assert results[0]["canonical_name"] == "tomato"
    assert results[0]["match_type"] == "exact"

def test_nonexistent_ingredient(db, seed_ingredients):

    results = search_ingredients(
        db=db,
        query="xyzabc"
    )

    assert results == []


#tests-> if not query:  return []
@pytest.mark.parametrize(
    "query",
    ["", " ", "   ", "\t", "\n"]
)
def test_empty_query(db, query):

    results = search_ingredients(
        db=db,
        query=query
    )

    assert results == []

def test_duplicate_ingredient_prevention(
    db,
    seed_ingredients
):

    results = search_ingredients(
        db=db,
        query="onion"
    )

    ingredient_ids = [
        item["ingredient_id"]
        for item in results
    ]

    assert len(ingredient_ids) == len(set(ingredient_ids))

    assert ingredient_ids.count(
        seed_ingredients["onion"]
    ) == 1

    assert len(results) == 2

@pytest.mark.parametrize(
    "limit,expected_count",
    [
        (1, 1),
        (2, 2),
        (5, 2),
        (10, 2)
    ]
)
def test_result_limit(
    db,
    seed_ingredients,
    limit,
    expected_count
):

    results = search_ingredients(
        db=db,
        query="on",
        limit=limit
    )

    assert len(results) == expected_count
    assert len(results) <= limit

@pytest.mark.parametrize(
    "limit",
    [0, -1, -10]
)
def test_invalid_limit(db, limit):

    with pytest.raises(
        ValueError,
        match="Limit must be greater than zero"
    ):
        search_ingredients(
            db=db,
            query="onion",
            limit=limit
        )

def test_prefix_matching_only(db, seed_ingredients):

    results = search_ingredients(
        db=db,
        query="mato"
    )

    assert results == []