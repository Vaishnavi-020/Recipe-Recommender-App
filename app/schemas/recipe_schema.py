from pydantic import BaseModel

class Instructions(BaseModel):
    recipe_id:int
    recipe_title:str
    cuisine:str
    instructions:str
    total_time:int