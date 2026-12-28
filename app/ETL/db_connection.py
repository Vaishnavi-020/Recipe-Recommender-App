from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.config import DATABASE_URL

database_url=DATABASE_URL

if not database_url:
    raise ValueError("DATABASE_URL not found in .env file")

engine=create_engine(database_url, pool_pre_ping=True)
SessionLocal=sessionmaker(bind=engine)

def get_db():
    db=SessionLocal()
    try:
        yield db
    finally:
        db.close()

# with engine.connect() as conn:
#     print('Connected to POSTGRESQL succesfully!')