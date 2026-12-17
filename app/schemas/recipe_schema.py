from pydantic import BaseModel

class Instructions(BaseModel):
    recipe_id:int
    recipe_title:str
    cuisine: str | None
    instructions: str | None
    total_time: int | None
