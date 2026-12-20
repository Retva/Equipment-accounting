from datetime import date
from decimal import Decimal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


class EquipmentBase(BaseModel):
    name: str = Field(min_length=1, max_length=200)
    inventory_number: str = Field(min_length=1, max_length=64)
    barcode: str = ""
    category: str
    status: str
    condition: str
    priority: str
    location_kind: str = "office"
    building: str = ""
    room: str = ""
    location: str = ""
    responsible: str
    purchase_date: date
    purchase_price: Decimal = Field(ge=0)
    next_maintenance: date | None = None
    warranty_until: date | None = None
    notes: str = ""
    image_emoji: str = "🖥️"


class EquipmentCreate(EquipmentBase):
    """DTO создания оборудования."""


class EquipmentUpdate(EquipmentBase):
    """DTO обновления оборудования."""


class EquipmentOut(EquipmentBase):
    model_config = ConfigDict(from_attributes=True)

    id: UUID


class MaintenanceEventOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    title: str
    equipment_name: str
    event_date: date
    time_label: str
    event_type: str
    color_hex: str


class StatsOut(BaseModel):
    total: int
    active: int
    in_repair: int
    total_value: float
    condition_distribution: dict[str, int]


class HealthOut(BaseModel):
    status: str
    database: str
    modules: list[str]
