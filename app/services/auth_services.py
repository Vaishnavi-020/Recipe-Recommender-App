from fastapi import HTTPException,Depends
from app.ETL.db_connection import get_db
from app.schemas.auth_schema import UserCreate,UserResponse
from sqlalchemy.orm import Session
from app.models import Users
from app.config import ACCESS_TOKEN_EXPIRE_MINUTES
from datetime import timedelta
from app.auth.security import create_access_token,hash_password

def signup_service(user:UserCreate,db:Session=Depends(get_db)):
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