from fastapi.security import OAuth2PasswordBearer
from fastapi import HTTPException,Depends
from app.auth.security import decode_access_token
from sqlalchemy.orm import Session
from app.ETL.db_connection import get_db
from app.models.users import Users

oauth2_scheme=OAuth2PasswordBearer(tokenUrl='/user/login')

def get_current_user(token:str=Depends(oauth2_scheme),
                     db:Session=Depends(get_db)):
    payload=decode_access_token(token)
    user_id:str=payload.get('sub')
    if not user_id:
        raise HTTPException(status_code=401,detail="Invalid token payload")
    user=db.query(Users).filter(Users.user_id==int(user_id)).first()
    if user is None:
        raise HTTPException(status_code=404,detail='No user found')

    return user