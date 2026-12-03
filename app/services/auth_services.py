from fastapi import HTTPException
from fastapi.security import OAuth2PasswordRequestForm
from app.ETL.db_connection import get_db
from app.schemas.auth_schema import UserCreate
from sqlalchemy.orm import Session
from app.models import Users
from app.config import ACCESS_TOKEN_EXPIRE_MINUTES
from datetime import timedelta
from app.auth.security import create_access_token,hash_password,verify_password
from app.auth.get_user import get_current_user

def signup_service(user:UserCreate,db:Session):
    try:
        existing_user=db.query(Users).filter(Users.email==user.email).first()
        if existing_user:
            raise HTTPException(status_code=409,detail='User with this email already exists')
        new_user=Users(
            username=user.username,
            email=user.email,
            hashed_password=hash_password(user.password)
        )

        db.add(new_user)
        db.flush()

        access_token=create_access_token(data={'sub':str(new_user.user_id)},
                                         expires_delta=timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES))
        db.commit()
        db.refresh(new_user)

        return {
            'access_token':access_token,
            'token_type':'bearer',
            'user':{
                'user_id':new_user.user_id,
                'username':new_user.username,
                'email':new_user.email
            }
        }

    except Exception:
        db.rollback()
        raise

def login_service(form_data:OAuth2PasswordRequestForm,db:Session):
    user=db.query(Users).filter(Users.email==form_data.username).first()
    if user and verify_password(form_data.password,user.hashed_password):
        access_token=create_access_token({'sub':str(user.user_id)},
                                         expires_delta=timedelta(minutes=30))
        return {'access_token':access_token,
                'token_type':'bearer',
                'user':{
                    'user_id':user.user_id,
                    'username':user.username,
                    'email':user.email
                }}
    raise HTTPException(status_code=401,
                        detail='Email and Password does not match')


def get_profile_service(user:Users):
    return {
        'user_id':user.user_id,
        'username':user.username,
        'email':user.email,
        'liked_recipes':[{
            'recipe_id':item.recipe.recipe_id,
            'recipe_title':item.recipe.recipe_title,
            'cuisine':item.recipe.cuisine
        }
        for item in user.liked_recipes
        ]
    }