"""Small bridge between the QML views and the Python service."""

import sqlite3

from PySide6.QtCore import QObject, Property, Signal, Slot

from src.services.equipment_service import EquipmentService


class AppController(QObject):
    dataChanged = Signal()
    feedbackChanged = Signal()

    def __init__(self, db):
        super().__init__()
        self.service = EquipmentService(db)
        self._query = ""
        self._status = ""
        self._maintenance_id = 0
        self._equipment = []
        self._maintenance = []
        self._choices = []
        self._summary = {}
        self._message = ""
        self._has_error = False
        self._refresh()

    @Property("QVariantList", notify=dataChanged)
    def equipmentRows(self):
        return self._equipment

    @Property("QVariantList", notify=dataChanged)
    def maintenanceRows(self):
        return self._maintenance

    @Property("QVariantList", notify=dataChanged)
    def equipmentChoices(self):
        return self._choices

    @Property("QVariantMap", notify=dataChanged)
    def summary(self):
        return self._summary

    @Property(str, notify=feedbackChanged)
    def message(self):
        return self._message

    @Property(bool, notify=feedbackChanged)
    def hasError(self):
        return self._has_error

    def _feedback(self, message, error=False):
        self._message = message
        self._has_error = error
        self.feedbackChanged.emit()

    def _refresh(self):
        self._choices = self.service.choices()
        if self._maintenance_id and not any(
            row["id"] == self._maintenance_id for row in self._choices
        ):
            self._maintenance_id = 0
        self._equipment = self.service.equipment(self._query, self._status)
        self._maintenance = self.service.maintenance(self._maintenance_id)
        self._summary = self.service.summary()
        self.dataChanged.emit()

    def _write(self, operation, message, *args):
        try:
            operation(*args)
        except ValueError as exc:
            self._feedback(str(exc), True)
            return False
        except sqlite3.Error:
            self._feedback("Не удалось записать данные. Проверьте доступ к файлу базы.", True)
            return False
        try:
            self._refresh()
        except sqlite3.Error:
            self._feedback("Изменения записаны, но не удалось обновить таблицы. Перезапустите приложение.", True)
            return True
        self._feedback(message)
        return True

    @Slot(str, str)
    def setEquipmentFilter(self, search, status):
        try:
            rows = self.service.equipment(search, status)
        except sqlite3.Error:
            self._feedback("Не удалось загрузить список техники.", True)
            return
        self._query, self._status = search, status
        self._equipment = rows
        self.dataChanged.emit()

    @Slot(int)
    def setMaintenanceFilter(self, equipment_id):
        try:
            rows = self.service.maintenance(equipment_id)
        except sqlite3.Error:
            self._feedback("Не удалось загрузить журнал обслуживания.", True)
            return
        self._maintenance_id = equipment_id
        self._maintenance = rows
        self.dataChanged.emit()

    @Slot(int, str, str, str, str, result=bool)
    def saveEquipment(self, record_id, number, name, status, hours):
        return self._write(
            self.service.save_equipment, "Данные техники сохранены.",
            record_id, number, name, status, hours,
        )

    @Slot(int, result=bool)
    def deleteEquipment(self, record_id):
        return self._write(self.service.delete_equipment, "Техника удалена.", record_id)

    @Slot(int, int, str, str, str, str, result=bool)
    def saveMaintenance(self, record_id, equipment_id, day, kind, cost, note):
        return self._write(
            self.service.save_maintenance, "Обслуживание сохранено.",
            record_id, equipment_id, day, kind, cost, note,
        )

    @Slot(int, result=bool)
    def deleteMaintenance(self, record_id):
        return self._write(self.service.delete_maintenance, "Обслуживание удалено.", record_id)
