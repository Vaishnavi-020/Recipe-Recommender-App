from .base import Base
from sqlalchemy import Column,BigInteger,ForeignKey,DateTime,func
from sqlalchemy.orm import relationship

class UserLikedRecipes(Base):
    __tablename__='user_liked_recipes'
    recipe_id=Column(BigInteger,ForeignKey('recipes.recipe_id'),primary_key=True,nullable=False)
    user_id=Column(BigInteger,ForeignKey('users.user_id'),primary_key=True,nullable=False)
    created_at=Column(DateTime(timezone=True),server_default=func.now(),nullable=False)

    users=relationship('Users',back_populates='liked_recipes')

    recipe=relationship('Recipe',back_populates='liked_recipes')