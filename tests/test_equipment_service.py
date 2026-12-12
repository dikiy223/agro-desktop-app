"""Integration tests against a fresh SQLite database (no GUI needed)."""

from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from src.services.equipment_service import EquipmentService, STATUSES
from src.storage.database import Database


class EquipmentServiceTests(unittest.TestCase):
    def setUp(self):
        temporary = TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.path = Path(temporary.name) / "test.sqlite3"
        self.service = EquipmentService(Database(self.path))

    def test_seed_and_persistence(self):
        original = self.service.summary()
        self.assertGreaterEqual(original["total"], 10)
        self.assertGreater(original["maintenanceCount"], 0)
        record_id = self.service.save_equipment(0, "TEST-73", "Тестовая техника", STATUSES[0], "125")
        reopened = EquipmentService(Database(self.path))
        self.assertEqual(reopened.summary()["total"], original["total"] + 1)
        self.assertEqual(reopened.summary()["maintenanceCount"], original["maintenanceCount"])
        self.assertEqual(reopened.equipment("TEST-73")[0]["id"], record_id)

    def test_equipment_crud_and_analytics(self):
        original = self.service.summary()
        record_id = self.service.save_equipment(0, "TEST-111", "Борона", STATUSES[1], "35")
        self.assertEqual(self.service.summary()["inUse"], original["inUse"] + 1)
        self.service.save_equipment(record_id, "TEST-111", "Культиватор", STATUSES[2], "47")
        self.assertEqual(
            self.service.equipment("КУЛЬТИВАТОР", STATUSES[2])[-1]["hours"], 47,
        )
        self.assertEqual(self.service.summary()["repair"], original["repair"] + 1)
        self.assertFalse(self.service.equipment("TEST-111", STATUSES[0]))
        self.service.delete_equipment(record_id)
        self.assertEqual(self.service.summary(), original)

    def test_maintenance_order_edit_delete_and_cascade(self):
        record_id = self.service.save_equipment(0, "TEST-111", "Борона", STATUSES[1], "35")
        first = self.service.save_maintenance(0, record_id, "2024-01-05", "Смазка", "35,50", "")
        second = self.service.save_maintenance(0, record_id, "2024-01-06", "Осмотр", "10.5", "Запись")
        self.assertEqual([row["id"] for row in self.service.maintenance(record_id)], [second, first])
        self.service.save_maintenance(first, record_id, "2024-02-01", "Ремонт", "38", "Готово")
        edited = self.service.maintenance(record_id)[0]
        self.assertEqual((edited["id"], edited["cost"], edited["note"]), (first, 38, "Готово"))
        self.assertIn("Борона", edited["equipment_name"])
        self.service.delete_maintenance(second)
        self.assertEqual(len(self.service.maintenance(record_id)), 1)
        self.service.delete_equipment(record_id)
        self.assertFalse(self.service.maintenance(record_id))

    def test_equipment_sorting_by_inventory_number(self):
        for number in ("TEST-SORT-C", "TEST-SORT-A", "TEST-SORT-B"):
            self.service.save_equipment(0, number, "Тест", STATUSES[0], "0")
        self.assertEqual(
            [row["number"] for row in self.service.equipment("test-sort")],
            ["TEST-SORT-A", "TEST-SORT-B", "TEST-SORT-C"],
        )

    def test_invalid_values_do_not_create_rows(self):
        record_id = self.service.save_equipment(0, "ТЕСТ-23", "Борона", STATUSES[1], "35")
        original = self.service.summary()
        for number, name, status, hours in [
            ("тест-23", "Борона", STATUSES[0], "0"),
            (" ", "Борона", STATUSES[0], "0"),
            ("TEST", " ", STATUSES[0], "0"),
            ("TEST", "Борона", "Неизвестный статус", "0"),
            ("TEST", "Борона", STATUSES[0], "-1"),
            ("TEST", "Борона", STATUSES[0], "1.5"),
        ]:
            with self.subTest(number=number, name=name, status=status, hours=hours):
                with self.assertRaises(ValueError):
                    self.service.save_equipment(0, number, name, status, hours)
        for machine, day, cost in [
            (record_id, "2024-02-30", "1"),
            (record_id, "20240101", "1"),
            (record_id, "2024-01-01", "-1"),
            (record_id, "2024-01-01", "nan"),
            (999999, "2024-01-01", "5"),
        ]:
            with self.subTest(machine=machine, day=day, cost=cost):
                with self.assertRaises(ValueError):
                    self.service.save_maintenance(0, machine, day, "ТО", cost, "")
        self.assertEqual(self.service.summary(), original)


if __name__ == "__main__":
    unittest.main()
