from fastapi import APIRouter, Depends, HTTPException,Query
from sqlalchemy.orm import Session

from app.ETL.db_connection import get_db
from app.schemas.recommendation_schema import (
    RecipeRecommendationRequest,
    RecipeRecommendationResponse,
)
from app.schemas.recipe_schema import Instructions
from app.services.recipe_recommendation import recommend_recipes
from app.services.recipe_instruction import get_instructions_service

router = APIRouter(
    prefix="/recipes",
    tags=["Recipe Recommendations"],
)


@router.post(
    "/recommend",
    response_model=RecipeRecommendationResponse,
)
def get_recommendations(
    payload: RecipeRecommendationRequest,
    page:int=Query(default=1,ge=1),
    page_size:int=Query(default=10,ge=1,le=10),
    db: Session = Depends(get_db),
):
    # Remove duplicate ingredient IDs
    selected_ids = list(set(payload.ingredient_ids))

    # Handle an empty selection
    if not selected_ids:
        raise HTTPException(
            status_code=400,
            detail="Please select at least one ingredient.",
        )

    # Get recommendations using the SQL-based service
    results = recommend_recipes(
        db=db,
        ingredient_ids=selected_ids,
        page=page,
        page_size=page_size
    )

    # Return the response in the expected schema
    return {
        "selected_ingredient_ids": selected_ids,
        **results   # Dixtionary unpacking
    }


@router.get('/instructions',response_model=Instructions)
def get_instructions(recipe_id:int,db:Session=Depends(get_db)):
    return get_instructions_service(recipe_id,db)
