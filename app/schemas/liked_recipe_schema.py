from pydantic import BaseModel

class LikeRecipe(BaseModel):
    recipe_id:int
    liked:bool