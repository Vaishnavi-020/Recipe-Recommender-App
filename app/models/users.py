from .base import Base
from sqlalchemy import Column,Integer,Text,BigInteger
from sqlalchemy.orm import relationship

class Users(Base):
    __tablename__='users'
    user_id=Column(BigInteger,primary_key=True,autoincrement=True)
    username=Column(Text,nullable=False)
    email=Column(Text,nullable=False,unique=True)
    hashed_password=Column(Text,nullable=False)

    liked_recipes=relationship('UserLikedRecipes',back_populates='users',cascade='all,delete-orphan')
