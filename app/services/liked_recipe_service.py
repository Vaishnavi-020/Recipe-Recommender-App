from fastapi import HTTPException
from app.schemas.liked_recipe_schema import LikeRecipe
from sqlalchemy.orm import Session
from app.models.recipe import Recipe
from sqlalchemy.dialects.postgresql import insert
from app.models.liked_recipes import UserLikedRecipes
from sqlalchemy import delete

def like_recipe_service(user_id,recipe_id,db:Session):
    existing_recipe=db.get(Recipe,recipe_id)
    if not existing_recipe:
        raise HTTPException(status_code=404,
                            detail='Recipe not found')
    stmt=insert(UserLikedRecipes).values(
        recipe_id=recipe_id,
        user_id=user_id
    ).on_conflict_do_nothing(
        index_elements=['user_id','recipe_id']
    )

    db.execute(stmt)
    db.commit()

    return{
        'recipe_id':recipe_id,
        'liked':True
    }

def unlike_recipe_service(recipe_id:int,user_id:int,db:Session):
    recipe=db.get(Recipe,recipe_id)
    if not recipe:
        raise HTTPException(status_code=404,
                            detail="Recipe not found")

    stmt=delete(UserLikedRecipes).where(
        UserLikedRecipes.user_id==user_id,
        UserLikedRecipes.recipe_id==recipe_id
    )

    db.execute(stmt)
    db.commit()

    return {
        "recipe_id":recipe_id,
        'liked':False
    }