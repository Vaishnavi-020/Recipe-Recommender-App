import os
from dotenv import load_dotenv

load_dotenv()

SECRET_KEY=os.getenv('SECRET_KEY')
JWT_ALGORITHM=os.getenv('JWT_ALGORITHM')
DATABASE_URL=os.getenv('DATABASE_URL')