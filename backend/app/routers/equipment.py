from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas import (
    EquipmentCreate,
    EquipmentOut,
    EquipmentUpdate,
    MaintenanceEventOut,
    StatsOut,
)
from app.services.equipment_service import EquipmentService

router = APIRouter(prefix="/api/v1", tags=["equipment"])


def _service(db: Session = Depends(get_db)) -> EquipmentService:
    return EquipmentService(db)


@router.get("/equipment", response_model=list[EquipmentOut])
def list_equipment(
    q: str | None = Query(default=None),
    status: str | None = Query(default=None),
    service: EquipmentService = Depends(_service),
) -> list[EquipmentOut]:
    return service.list_equipment(query=q, status_filter=status)


@router.get("/equipment/{equipment_id}", response_model=EquipmentOut)
def get_equipment(
    equipment_id: UUID,
    service: EquipmentService = Depends(_service),
) -> EquipmentOut:
    return service.get(equipment_id)


@router.post("/equipment", response_model=EquipmentOut, status_code=201)
def create_equipment(
    payload: EquipmentCreate,
    service: EquipmentService = Depends(_service),
) -> EquipmentOut:
    return service.create(payload)


@router.put("/equipment/{equipment_id}", response_model=EquipmentOut)
def update_equipment(
    equipment_id: UUID,
    payload: EquipmentUpdate,
    service: EquipmentService = Depends(_service),
) -> EquipmentOut:
    return service.update(equipment_id, payload)


@router.delete("/equipment/{equipment_id}", status_code=204)
def delete_equipment(
    equipment_id: UUID,
    service: EquipmentService = Depends(_service),
) -> None:
    service.delete(equipment_id)


@router.get("/stats", response_model=StatsOut)
def get_stats(service: EquipmentService = Depends(_service)) -> StatsOut:
    return service.stats()


@router.get("/maintenance", response_model=list[MaintenanceEventOut])
def list_maintenance(
    service: EquipmentService = Depends(_service),
) -> list[MaintenanceEventOut]:
    return service.list_maintenance()
