from dataclasses import dataclass

STATUSES = ("Исправна", "В эксплуатации", "На ремонте")


@dataclass(frozen=True)
class Equipment:
    id: int
    number: str
    name: str
    status: str
    hours: int


@dataclass(frozen=True)
class MaintenanceRecord:
    id: int
    equipment_id: int
    date: str
    kind: str
    cost: float
    note: str
