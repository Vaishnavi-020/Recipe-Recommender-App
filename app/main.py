import os

from fastapi import FastAPI
import app.models
from app.routers.search_ingredeint import router as ingredient_router
from app.routers.recommendation import router as recommender_router
from app.routers.auth_routers import router as auth_router
from app.routers.liked_recipe import router as like_router
from fastapi.middleware.cors import CORSMiddleware

app=FastAPI(title="Recipe Recommender API")

allowed_origins = [
    "http://127.0.0.1:5500",
    "http://localhost:5500",
]

frontend_url = os.getenv("FRONTEND_URL", "").strip().rstrip("/")
if frontend_url:
    allowed_origins.append(frontend_url)

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"],
)


app.include_router(ingredient_router)
app.include_router(recommender_router)
app.include_router(auth_router)
app.include_router(like_router)