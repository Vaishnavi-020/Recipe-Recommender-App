from fastapi import APIRouter,Depends
from app.services.auth_services import signup_service
from app.ETL.db_connection import get_db
from sqlalchemy.orm import Session
from app.schemas.auth_schema import Token,UserCreate

router=APIRouter(tags=['Auth'],prefix='/user')

@router.post("/signup",response_model=Token)
def signup(user:UserCreate,db:Session=Depends(get_db)):
    return signup_service(user,db)