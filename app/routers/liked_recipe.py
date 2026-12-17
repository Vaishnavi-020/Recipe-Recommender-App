from fastapi import APIRouter,Depends
from sqlalchemy.orm import Session
from app.services.liked_recipe_service import like_recipe_service,unlike_recipe_service
from app.schemas.liked_recipe_schema import LikeRecipe
from app.models.users import Users
from app.auth.get_user import get_current_user,get_db

router=APIRouter(tags=['Liked Recipes'])

@router.put('/recipe/{recipe_id}/like',response_model=LikeRecipe)
def like_recipe(recipe_id:int,
                user:Users=Depends(get_current_user),
                db:Session=Depends(get_db)):
    return like_recipe_service(user.user_id,recipe_id,db)

@router.delete('/recipe/{recipe_id}/dislike')
def unlike_recipe(recipe_id:int,
                  user:Users=Depends(get_current_user),
                  db:Session=Depends(get_db)):
    return unlike_recipe_service(recipe_id,user.user_id,db)

