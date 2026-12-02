from fastapi import HTTPException
from sqlalchemy.orm import Session
from app.models.recipe import Recipe

def get_instructions_service(recipe_id:int,db:Session):
    recipe=db.query(Recipe).filter(Recipe.recipe_id==recipe_id).first()
    if not recipe:
        raise HTTPException(status_code=404,detail="Recipe not found")
    return {
        'recipe_id':recipe.recipe_id,
        'recipe_title':recipe.recipe_title,
        'cuisine':recipe.cuisine,
        'instructions':recipe.instructions,
        'total_time':recipe.total_time_minutes
    }