"""Точка входа API — интеграция модулей роутеров, сервисов и PostgreSQL."""

from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.exc import SQLAlchemyError

from app.config import settings
from app.database import Base, SessionLocal, engine
from app.routers import equipment, health
from app.services.equipment_service import EquipmentService


@asynccontextmanager
async def lifespan(_: FastAPI):
    try:
        Base.metadata.create_all(bind=engine)
        db = SessionLocal()
        try:
            EquipmentService(db).seed_if_empty()
        finally:
            db.close()
    except (SQLAlchemyError, OSError, UnicodeDecodeError) as exc:
        # БД может быть недоступна / проблема кодировки Windows —
        # клиент использует offline-режим.
        print(f"[startup] database init skipped: {exc}")
    yield


app = FastAPI(
    title=settings.app_name,
    version="1.0.0",
    description=(
        "REST API модуля учёта оборудования. "
        "Интегрирует сервисный слой, ORM и PostgreSQL."
    ),
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins + ["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health.router)
app.include_router(equipment.router)
