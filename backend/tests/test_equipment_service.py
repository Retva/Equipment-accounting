"""ПК 2.4 — тестовые сценарии сервисного модуля (без живой БД через sqlite)."""

from datetime import date
from decimal import Decimal

import pytest
from fastapi import HTTPException
from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker
from sqlalchemy.pool import StaticPool

from app.database import Base
from app.schemas import EquipmentCreate
from app.services.equipment_service import EquipmentService


@pytest.fixture()
def db() -> Session:
    engine = create_engine(
        "sqlite+pysqlite:///:memory:",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(engine)
    SessionLocal = sessionmaker(bind=engine)
    session = SessionLocal()
    try:
        yield session
    finally:
        session.close()


def _payload(inventory: str = "EQ-TEST-001") -> EquipmentCreate:
    return EquipmentCreate(
        name="Test Laptop",
        inventory_number=inventory,
        barcode="4609990000001",
        category="Ноутбуки",
        status="active",
        condition="good",
        priority="medium",
        location_kind="office",
        building="Корпус А",
        room="Каб. 101",
        location="Кабинет · Корпус А · Каб. 101",
        responsible="Тест",
        purchase_date=date(2024, 1, 1),
        purchase_price=Decimal("1000"),
        notes="",
        image_emoji="💻",
    )


def test_create_and_list(db: Session) -> None:
    service = EquipmentService(db)
    created = service.create(_payload())
    assert created.name == "Test Laptop"
    items = service.list_equipment()
    assert len(items) == 1


def test_duplicate_inventory_rejected(db: Session) -> None:
    service = EquipmentService(db)
    service.create(_payload())
    with pytest.raises(HTTPException) as exc:
        service.create(_payload())
    assert exc.value.status_code == 409


def test_stats_aggregation(db: Session) -> None:
    service = EquipmentService(db)
    service.create(_payload("EQ-1"))
    service.create(_payload("EQ-2").model_copy(update={"status": "inRepair"}))
    stats = service.stats()
    assert stats.total == 2
    assert stats.active == 1
    assert stats.in_repair == 1


def test_delete_missing_raises(db: Session) -> None:
    service = EquipmentService(db)
    from uuid import uuid4

    with pytest.raises(HTTPException) as exc:
        service.delete(uuid4())
    assert exc.value.status_code == 404
