from fastapi import APIRouter,Depends
from fastapi.security import OAuth2PasswordRequestForm
from app.services.auth_services import signup_service,login_service,get_profile_service
from app.models.users import Users
from app.ETL.db_connection import get_db
from sqlalchemy.orm import Session
from app.schemas.auth_schema import Token,UserCreate,UserProfile
from app.auth.get_user import get_current_user

router=APIRouter(tags=['Auth'],prefix='/user')

@router.post("/signup",response_model=Token)
def signup(user:UserCreate,db:Session=Depends(get_db)):
    return signup_service(user,db)

@router.post("/login",response_model=Token)
def login(form_data:OAuth2PasswordRequestForm=Depends(),db:Session=Depends(get_db)):
    return login_service(form_data,db)

@router.get('/profile',response_model=UserProfile)
def get_profile(user:Users=Depends(get_current_user)):
    return get_profile_service(user)