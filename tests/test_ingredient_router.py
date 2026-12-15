import pytest
from fastapi.testclient import TestClient

from app.ETL.db_connection import get_db
from app.main import app


@pytest.fixture(scope="function")
def client(db):
    def override_get_db():
        yield db

    app.dependency_overrides[get_db] = override_get_db

    try:
        with TestClient(app) as test_client:
            yield test_client
    finally:
        app.dependency_overrides.pop(get_db, None)


def test_search_ingredient_success(
    client,
    seed_ingredients
):

    response = client.get(
        "/ingredients/search",
        params={"q": "tomato"}
    )

    assert response.status_code == 200

    data = response.json()

    assert data == {
        "query": "tomato",
        "results": [
            {
                "ingredient_id": seed_ingredients["tomato"],
                "canonical_name": "tomato",
                "matched_name": "tomato",
                "match_type": "exact"
            }
        ]
    }

@pytest.mark.parametrize(
    "query,canonical_name,matched_name,match_type",
    [
        ("tomato", "tomato", "tomato", "exact"),
        ("besan", "gram flour", "besan", "alias"),
        ("tom", "tomato", "tomato", "partial"),
        ("besa", "gram flour", "besan", "partial_alias"),
        ("ALOO", "potato", "aloo", "alias"),
        ("  garlic  ", "garlic", "garlic", "exact")
    ]
)
def test_search_match_types(
    client,
    seed_ingredients,
    query,
    canonical_name,
    matched_name,
    match_type
):

    response = client.get(
        "/ingredients/search",
        params={"q": query}
    )

    assert response.status_code == 200

    data = response.json()

    assert len(data["results"]) == 1

    result = data["results"][0]

    assert result["canonical_name"] == canonical_name
    assert result["matched_name"] == matched_name
    assert result["match_type"] == match_type

def test_missing_query_parameter(client):

    response = client.get("/ingredients/search")

    assert response.status_code == 422

    errors = response.json()["detail"]

    assert any(
        error["loc"] == ["query", "q"]
        for error in errors
    )

def test_empty_query_parameter(client):

    response = client.get(
        "/ingredients/search",
        params={"q": ""}
    )

    assert response.status_code == 422

def test_whitespace_query_parameter(client):

    response = client.get(
        "/ingredients/search",
        params={"q": "   "}
    )

    assert response.status_code == 200

    assert response.json() == {
        "query": "",
        "results": []
    }

@pytest.mark.parametrize(
    "length,expected_status",
    [
        (1, 200),
        (99, 200),
        (100, 200),
        (101, 422),
        (200, 422)
    ]
)
def test_query_length_validation(
    client,
    length,
    expected_status
):

    response = client.get(
        "/ingredients/search",
        params={"q": "x" * length}
    )

    assert response.status_code == expected_status

@pytest.mark.parametrize(
    "limit",
    [1, 10, 49, 50]
)
def test_valid_limit_parameter(
    client,
    seed_ingredients,
    limit
):

    response = client.get(
        "/ingredients/search",
        params={
            "q": "onion",
            "limit": limit
        }
    )

    assert response.status_code == 200

    results = response.json()["results"]

    assert len(results) <= limit
    assert len(results) == min(limit, 2)

from app.models.ingredients import Ingredients


def test_default_limit(client, db):

    ingredients = [
        Ingredients(
            canonical_name=f"test_ingredient_{i}"
        )
        for i in range(15)
    ]

    db.add_all(ingredients)
    db.commit()

    response = client.get(
        "/ingredients/search",
        params={"q": "test"}
    )

    assert response.status_code == 200
    assert len(response.json()["results"]) == 10

def test_search_no_results(
    client,
    seed_ingredients
):

    response = client.get(
        "/ingredients/search",
        params={"q": "xyzabc"}
    )

    assert response.status_code == 200

    assert response.json() == {
        "query": "xyzabc",
        "results": []
    }

def test_response_structure(
    client,
    seed_ingredients
):

    response = client.get(
        "/ingredients/search",
        params={"q": "besan"}
    )

    assert response.status_code == 200

    data = response.json()

    assert isinstance(data, dict)
    assert isinstance(data["query"], str)
    assert isinstance(data["results"], list)

    assert len(data["results"]) > 0

    for result in data["results"]:

        assert set(result.keys()) == {
            "ingredient_id",
            "canonical_name",
            "matched_name",
            "match_type"
        }

        assert isinstance(result["ingredient_id"], int)
        assert isinstance(result["canonical_name"], str)
        assert isinstance(result["matched_name"], str)

        assert result["match_type"] in {
            "exact",
            "alias",
            "partial",
            "partial_alias"
        }

def test_response_query_formatting(
    client,
    seed_ingredients
):

    response = client.get(
        "/ingredients/search",
        params={"q": "  BESAN  "}
    )

    assert response.status_code == 200

    data = response.json()

    assert data["query"] == "BESAN"

    assert data["results"][0]["canonical_name"] == (
        "gram flour"
    )
