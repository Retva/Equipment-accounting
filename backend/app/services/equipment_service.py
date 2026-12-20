"""Сервисный модуль бизнес-логики учёта оборудования."""

from __future__ import annotations

from datetime import date, timedelta
from decimal import Decimal
from uuid import UUID

from fastapi import HTTPException, status
from sqlalchemy import Select, func, select
from sqlalchemy.orm import Session

from app.models import EquipmentRow, MaintenanceEventRow
from app.schemas import EquipmentCreate, EquipmentUpdate, StatsOut


class EquipmentService:
    """Инкапсулирует CRUD и агрегации — отдельный интегрируемый модуль."""

    def __init__(self, db: Session) -> None:
        self._db = db

    def list_equipment(
        self,
        *,
        query: str | None = None,
        status_filter: str | None = None,
    ) -> list[EquipmentRow]:
        stmt: Select[tuple[EquipmentRow]] = select(EquipmentRow).order_by(
            EquipmentRow.created_at.desc()
        )
        rows = list(self._db.scalars(stmt).all())
        if query:
            q = query.lower()
            rows = [
                r
                for r in rows
                if q in r.name.lower()
                or q in r.inventory_number.lower()
                or q in r.category.lower()
                or q in (r.barcode or "").lower()
                or q in (r.responsible or "").lower()
            ]
        if status_filter:
            rows = [r for r in rows if r.status == status_filter]
        return rows

    def get(self, equipment_id: UUID) -> EquipmentRow:
        row = self._db.get(EquipmentRow, equipment_id)
        if row is None:
            raise HTTPException(status.HTTP_404_NOT_FOUND, "Оборудование не найдено")
        return row

    def create(self, payload: EquipmentCreate) -> EquipmentRow:
        exists = self._db.scalar(
            select(EquipmentRow).where(
                EquipmentRow.inventory_number == payload.inventory_number
            )
        )
        if exists:
            raise HTTPException(
                status.HTTP_409_CONFLICT,
                "Инвентарный номер уже существует",
            )
        row = EquipmentRow(**payload.model_dump())
        self._db.add(row)
        self._db.commit()
        self._db.refresh(row)
        return row

    def update(self, equipment_id: UUID, payload: EquipmentUpdate) -> EquipmentRow:
        row = self.get(equipment_id)
        for key, value in payload.model_dump().items():
            setattr(row, key, value)
        self._db.commit()
        self._db.refresh(row)
        return row

    def delete(self, equipment_id: UUID) -> None:
        row = self.get(equipment_id)
        self._db.delete(row)
        self._db.commit()

    def stats(self) -> StatsOut:
        rows = self.list_equipment()
        distribution: dict[str, int] = {}
        total_value = 0.0
        active = 0
        in_repair = 0
        for row in rows:
            distribution[row.condition] = distribution.get(row.condition, 0) + 1
            total_value += float(row.purchase_price)
            if row.status == "active":
                active += 1
            if row.status == "inRepair":
                in_repair += 1
        return StatsOut(
            total=len(rows),
            active=active,
            in_repair=in_repair,
            total_value=total_value,
            condition_distribution=distribution,
        )

    def list_maintenance(self) -> list[MaintenanceEventRow]:
        stmt = select(MaintenanceEventRow).order_by(MaintenanceEventRow.event_date)
        return list(self._db.scalars(stmt).all())

    def seed_if_empty(self) -> int:
        count = self._db.scalar(select(func.count()).select_from(EquipmentRow)) or 0
        if count > 0:
            return 0

        today = date.today()
        samples = [
            EquipmentRow(
                name='MacBook Pro 16"',
                inventory_number="EQ-2024-001",
                barcode="4601234567890",
                category="Ноутбуки",
                status="active",
                condition="good",
                priority="high",
                location_kind="office",
                building="Корпус А",
                room="Каб. 312",
                location="Кабинет · Корпус А · Каб. 312",
                responsible="Анна К.",
                purchase_date=date(2024, 3, 12),
                purchase_price=Decimal("289000"),
                next_maintenance=today + timedelta(days=20),
                warranty_until=date(2027, 3, 12),
                image_emoji="💻",
            ),
            EquipmentRow(
                name="Canon imageRUNNER",
                inventory_number="EQ-2023-088",
                barcode="4601234567892",
                category="Оргтехника",
                status="inRepair",
                condition="worn",
                priority="high",
                location_kind="warehouse",
                building="Склад 1",
                room="Зона C",
                location="Склад · Склад 1 · Зона C",
                responsible="Сервис-центр",
                purchase_date=date(2023, 6, 20),
                purchase_price=Decimal("175000"),
                next_maintenance=today + timedelta(days=3),
                warranty_until=date(2025, 6, 20),
                notes="Замена термоузла",
                image_emoji="🖨️",
            ),
            EquipmentRow(
                name="Cisco Catalyst 9300",
                inventory_number="EQ-2021-007",
                barcode="4601234567895",
                category="Сеть",
                status="active",
                condition="good",
                priority="high",
                location_kind="building",
                building="Корпус А",
                room="Серверная R1",
                location="Корпус · Корпус А · Серверная R1",
                responsible="ИТ-отдел",
                purchase_date=date(2021, 8, 30),
                purchase_price=Decimal("420000"),
                next_maintenance=today + timedelta(days=5),
                warranty_until=date(2026, 8, 30),
                image_emoji="📡",
            ),
            EquipmentRow(
                name="HP LaserJet Pro",
                inventory_number="EQ-2020-055",
                barcode="4601234567896",
                category="Оргтехника",
                status="missing",
                condition="broken",
                priority="high",
                location_kind="warehouse",
                building="Неизвестно",
                room="—",
                location="Склад · Неизвестно",
                responsible="Аудит",
                purchase_date=date(2020, 4, 10),
                purchase_price=Decimal("38000"),
                notes="Не найдено при инвентаризации",
                image_emoji="🖨️",
            ),
            EquipmentRow(
                name='Dell UltraSharp 27"',
                inventory_number="EQ-2024-014",
                barcode="4601234567891",
                category="Мониторы",
                status="active",
                condition="newItem",
                priority="medium",
                location_kind="office",
                building="Корпус Б",
                room="Каб. 105",
                location="Кабинет · Корпус Б · Каб. 105",
                responsible="Игорь М.",
                purchase_date=date(2025, 11, 5),
                purchase_price=Decimal("54000"),
                next_maintenance=today + timedelta(days=90),
                warranty_until=date(2028, 11, 5),
                image_emoji="🖥️",
            ),
        ]
        events = [
            MaintenanceEventRow(
                title="Плановое ТО",
                equipment_name="Canon imageRUNNER",
                event_date=today + timedelta(days=3),
                time_label="10:00 — 12:00",
                event_type="Ремонт",
                color_hex="#FF9F43",
            ),
            MaintenanceEventRow(
                title="Инвентаризация",
                equipment_name="Склад · Зона A",
                event_date=today,
                time_label="09:00 — 13:00",
                event_type="Аудит",
                color_hex="#A78BFA",
            ),
            MaintenanceEventRow(
                title="Калибровка",
                equipment_name="Cisco Catalyst 9300",
                event_date=today + timedelta(days=5),
                time_label="14:30 — 16:00",
                event_type="Сервис",
                color_hex="#4B8BFF",
            ),
        ]
        self._db.add_all(samples + events)
        self._db.commit()
        return len(samples)
