"""Operations and validation for the equipment register."""

import math
import sqlite3
from dataclasses import asdict
from datetime import date

from src.models.equipment import Equipment, MaintenanceRecord, STATUSES


def require_text(value, label, max_length):
    value = value.strip()
    if not value:
        raise ValueError(f"Заполните поле «{label}».")
    if len(value) > max_length:
        raise ValueError(f"Поле «{label}» должно содержать не больше {max_length} символов.")
    return value


class EquipmentService:
    def __init__(self, database):
        self.database = database

    def equipment(self, search="", status=""):
        with self.database.connect() as conn:
            rows = conn.execute(
                """SELECT id, number, name, status, hours FROM equipment
                   ORDER BY number COLLATE NOCASE, id"""
            ).fetchall()
        # SQLite's default NOCASE cannot fold Cyrillic.
        search = search.strip().casefold()
        return [
            asdict(Equipment(**dict(row))) for row in rows
            if (status not in STATUSES or row["status"] == status)
            and (search in row["name"].casefold() or search in row["number"].casefold())
        ]

    def maintenance(self, equipment_id=0):
        with self.database.connect() as conn:
            rows = conn.execute(
                """SELECT m.id, m.equipment_id, e.number || ' · ' || e.name AS equipment_name,
                          m.date, m.kind, m.cost, m.note
                   FROM maintenance AS m JOIN equipment AS e ON m.equipment_id = e.id
                   WHERE (? = 0 OR m.equipment_id = ?)
                   ORDER BY m.date DESC, m.id DESC""",
                (equipment_id, equipment_id),
            ).fetchall()
        result = []
        for row in rows:
            fields = dict(row)
            equipment_name = fields.pop("equipment_name")
            result.append(asdict(MaintenanceRecord(**fields)) | {"equipment_name": equipment_name})
        return result

    def choices(self):
        return [
            {"id": row["id"], "label": f'{row["number"]} · {row["name"]}'}
            for row in self.equipment()
        ]

    def summary(self):
        with self.database.connect() as conn:
            equipment = conn.execute(
                """SELECT COUNT(*) AS total,
                          COUNT(CASE WHEN status = ? THEN 1 END) AS ready,
                          COUNT(CASE WHEN status = ? THEN 1 END) AS inUse,
                          COUNT(CASE WHEN status = ? THEN 1 END) AS repair
                   FROM equipment""",
                STATUSES,
            ).fetchone()
            maintenance = conn.execute(
                """SELECT COUNT(*) AS maintenanceCount,
                          COALESCE(SUM(cost), 0) AS maintenanceCost FROM maintenance"""
            ).fetchone()
        result = dict(equipment) | dict(maintenance)
        result["inUsePercent"] = round(100 * result["inUse"] / result["total"], 1) if result["total"] else 0
        return result

    def save_equipment(self, record_id, number, name, status, hours):
        number = require_text(number, "Инвентарный номер", 24)
        name = require_text(name, "Наименование", 80)
        if status not in STATUSES:
            raise ValueError("Выберите корректный статус техники.")
        try:
            hours = int(str(hours).strip())
        except (TypeError, ValueError):
            raise ValueError("Моточасы должны быть целым неотрицательным числом.") from None
        if not 0 <= hours <= 1_000_000:
            raise ValueError("Моточасы должны быть в диапазоне от 0 до 1 000 000.")
        with self.database.connect() as conn:
            # Lock before checking case-insensitive duplicates (including Cyrillic).
            conn.execute("BEGIN IMMEDIATE")
            others = conn.execute("SELECT number FROM equipment WHERE id != ?", (record_id or 0,))
            if any(row["number"].casefold() == number.casefold() for row in others):
                raise ValueError("Этот инвентарный номер уже используется.")
            try:
                if record_id:
                    cursor = conn.execute(
                        "UPDATE equipment SET number=?, name=?, status=?, hours=? WHERE id=?",
                        (number, name, status, hours, record_id),
                    )
                    if cursor.rowcount == 0:
                        raise ValueError("Техника не найдена.")
                    return record_id
                return conn.execute(
                    "INSERT INTO equipment(number, name, status, hours) VALUES (?, ?, ?, ?)",
                    (number, name, status, hours),
                ).lastrowid
            except sqlite3.IntegrityError:
                raise ValueError("Не удалось сохранить технику: проверьте введённые данные.") from None

    def delete_equipment(self, record_id):
        with self.database.connect() as conn:
            if conn.execute("DELETE FROM equipment WHERE id=?", (record_id,)).rowcount == 0:
                raise ValueError("Техника не найдена.")

    def save_maintenance(self, record_id, equipment_id, day, kind, cost, note):
        day = day.strip()
        try:
            if date.fromisoformat(day).isoformat() != day:
                raise ValueError
        except ValueError:
            raise ValueError("Введите существующую дату в формате ГГГГ-ММ-ДД.") from None
        kind = require_text(kind, "Вид обслуживания", 80)
        try:
            cost = float(cost.strip().replace(",", "."))
        except (ValueError, OverflowError):
            raise ValueError("Введите стоимость числом, например 2500,50.") from None
        if not math.isfinite(cost) or cost < 0:
            raise ValueError("Стоимость должна быть конечным неотрицательным числом.")
        values = (equipment_id, day, kind, cost, note.strip())
        with self.database.connect() as conn:
            if conn.execute("SELECT id FROM equipment WHERE id=?", (equipment_id,)).fetchone() is None:
                raise ValueError("Выберите технику из списка.")
            try:
                if record_id:
                    cursor = conn.execute(
                        """UPDATE maintenance SET equipment_id=?, date=?, kind=?, cost=?, note=?
                           WHERE id=?""",
                        (*values, record_id),
                    )
                    if cursor.rowcount == 0:
                        raise ValueError("Запись обслуживания не найдена.")
                    return record_id
                return conn.execute(
                    "INSERT INTO maintenance(equipment_id, date, kind, cost, note) VALUES (?, ?, ?, ?, ?)",
                    values,
                ).lastrowid
            except sqlite3.IntegrityError:
                raise ValueError("Не удалось сохранить обслуживание: проверьте введённые данные.") from None

    def delete_maintenance(self, record_id):
        with self.database.connect() as conn:
            if conn.execute("DELETE FROM maintenance WHERE id=?", (record_id,)).rowcount == 0:
                raise ValueError("Запись обслуживания не найдена.")
