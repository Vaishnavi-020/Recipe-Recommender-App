import os

import pytest
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from fastapi.testclient import TestClient

from app.main import app
from app.ETL.db_connection import get_db
from app.models.ingredients import Ingredients
from app.models.alias_names import AliasNames
from app.models.base import Base

load_dotenv()

TEST_DATABASE_URL = os.environ["TEST_DATABASE_URL"]

engine = create_engine(TEST_DATABASE_URL)

TestingSessionLocal = sessionmaker(
    bind=engine,
    autoflush=False,
    expire_on_commit=False
)

@pytest.fixture(scope="session", autouse=True)
def setup_test_database():

    if engine.url.database != "recipe_test_db":
        raise RuntimeError(
            "Tests must run on the test database only"
        )

    Base.metadata.create_all(bind=engine)

    try:
        yield
    finally:
        Base.metadata.drop_all(bind=engine)
        engine.dispose()


@pytest.fixture(scope="function")
def db(setup_test_database):

    connection = engine.connect()
    transaction = connection.begin()

    session = TestingSessionLocal(
        bind=connection,
        join_transaction_mode="create_savepoint"
    )

    try:
        yield session
    finally:
        session.close()
        transaction.rollback()
        connection.close()

@pytest.fixture(scope="function")
def seed_ingredients(db):

    onion = Ingredients(canonical_name="onion")
    tomato = Ingredients(canonical_name="tomato")
    gram_flour = Ingredients(canonical_name="gram flour")
    onion_powder = Ingredients(canonical_name="onion powder")
    potato = Ingredients(canonical_name="potato")
    garlic = Ingredients(canonical_name="garlic")

    db.add_all([
        onion,
        tomato,
        gram_flour,
        onion_powder,
        potato,
        garlic
    ])

    db.flush()

    aliases = [
        AliasNames(
            ingredient_id=gram_flour.ingredient_id,
            alias_name="besan"
        ),
        AliasNames(
            ingredient_id=onion.ingredient_id,
            alias_name="pyaz"
        ),
        AliasNames(
            ingredient_id=onion.ingredient_id,
            alias_name="onions"
        ),
        AliasNames(
            ingredient_id=potato.ingredient_id,
            alias_name="aloo"
        ),
        AliasNames(
            ingredient_id=garlic.ingredient_id,
            alias_name="lahsun"
        )
    ]

    db.add_all(aliases)
    db.commit()

    return {
        "onion": onion.ingredient_id,
        "tomato": tomato.ingredient_id,
        "gram_flour": gram_flour.ingredient_id,
        "onion_powder": onion_powder.ingredient_id,
        "potato": potato.ingredient_id,
        "garlic": garlic.ingredient_id
    }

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
