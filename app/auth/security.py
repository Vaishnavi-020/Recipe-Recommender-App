from passlib.context import CryptContext
from jose import JWTError,jwt
from datetime import timedelta,datetime,timezone
from app.config import SECRET_KEY,JWT_ALGORITHM
from fastapi import HTTPException,status

pwd_context=CryptContext(schemes=['argon2'])

def hash_password(password:str)->str:
    return pwd_context.hash(password)

def verify_password(plain_password:str,hashed_password:str)->bool:
    return pwd_context.verify(plain_password,hashed_password)

def create_access_token(data:dict,expires_delta:timedelta | None=None):
    to_encode=data.copy()

    if expires_delta:
        expires=datetime.now(timezone.utc)+expires_delta
    else:
        expires=datetime.now(timezone.utc)+timedelta(minutes=15)

    to_encode.update({'exp':expires})

    return jwt.encode(to_encode,SECRET_KEY,algorithm=JWT_ALGORITHM)

def decode_access_token(token:str):
    try:
        payload=jwt.decode(token,SECRET_KEY,algorithms=[JWT_ALGORITHM])
        return payload
    except JWTError:
        raise HTTPException(status_code=401,detail="Invalid or expired token")