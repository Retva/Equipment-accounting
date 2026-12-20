from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas import HealthOut

router = APIRouter(tags=["health"])


@router.get("/health", response_model=HealthOut)
def health(db: Session = Depends(get_db)) -> HealthOut:
    db_status = "ok"
    try:
        db.execute(text("SELECT 1"))
    except Exception:  # noqa: BLE001 — диагностика интеграции с БД
        db_status = "unavailable"

    return HealthOut(
        status="ok" if db_status == "ok" else "degraded",
        database=db_status,
        modules=[
            "api_gateway",
            "equipment_service",
            "maintenance_module",
            "postgres_storage",
            "flutter_client",
        ],
    )
