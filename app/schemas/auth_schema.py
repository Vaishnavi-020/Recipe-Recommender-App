from pydantic import BaseModel,EmailStr

class UserCreate(BaseModel):
    username:str
    email:EmailStr
    password:str

class UserResponse(BaseModel):
    user_id:int
    username:str
    email:EmailStr

class Token(BaseModel):
    access_token:str
    token_type:str
    user:UserResponse

class LikedRecipes(BaseModel):
    recipe_id:int
    recipe_title:str
    cuisine:str

class UserProfile(BaseModel):
    user_id:int
    username:str
    email:EmailStr
    liked_recipes:list[LikedRecipes]