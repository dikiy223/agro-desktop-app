import sqlite3
from contextlib import contextmanager
from pathlib import Path

from src.models.equipment import STATUSES

SCHEMA = """
CREATE TABLE IF NOT EXISTS equipment (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    number TEXT NOT NULL COLLATE NOCASE UNIQUE CHECK (length(trim(number)) BETWEEN 1 AND 24),
    name TEXT NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 80),
    status TEXT NOT NULL CHECK (status IN ('Исправна', 'В эксплуатации', 'На ремонте')),
    hours INTEGER NOT NULL CHECK (typeof(hours) = 'integer' AND hours BETWEEN 0 AND 1000000)
);
CREATE TABLE IF NOT EXISTS maintenance (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    equipment_id INTEGER NOT NULL REFERENCES equipment(id) ON DELETE CASCADE,
    date TEXT NOT NULL,
    kind TEXT NOT NULL CHECK (length(trim(kind)) BETWEEN 1 AND 80),
    cost REAL NOT NULL CHECK (cost >= 0),
    note TEXT NOT NULL DEFAULT ''
);
CREATE INDEX IF NOT EXISTS idx_maintenance_equipment ON maintenance(equipment_id);
CREATE TABLE IF NOT EXISTS app_meta (
    key TEXT PRIMARY KEY NOT NULL
);
"""

SEED_EQUIPMENT = (
    ("TR-01", "Трактор МТЗ-82", 1, 1420),
    ("TR-02", "Трактор Кировец К-742", 0, 980),
    ("TR-03", "Трактор Беларус-1221", 2, 2210),
    ("KM-01", "Комбайн Акрос 595", 1, 760),
    ("KM-02", "Комбайн Полесье", 0, 840),
    ("PL-01", "Плуг ПЛН-5-35", 0, 300),
    ("SE-01", "Сеялка СЗ-3,6", 1, 412),
    ("SE-02", "Сеялка Amazone", 0, 620),
    ("OP-01", "Опрыскиватель ОП-2000", 2, 1350),
    ("PR-01", "Прицеп 2ПТС-4", 1, 710),
    ("KP-01", "Культиватор КПС-4", 0, 513),
    ("PS-01", "Пресс-подборщик ПРФ-145", 0, 201),
)

SEED_MAINTENANCE = (
    ("TR-01", "2026-03-16", "Замена масла", 4500.0, "Использовано 9 л."),
    ("TR-01", "2026-05-10", "Плановый осмотр", 800.0, "Проверено давление в шинах."),
    ("TR-03", "2026-04-04", "Диагностика", 2750.0, "Проверить гидравлику."),
    ("KM-02", "2026-06-11", "Подготовка к уборке", 5300.0, "Заменены фильтры."),
    ("OP-01", "2026-04-17", "Ремонт насоса", 9200.0, "Требуется контрольный запуск."),
)


class StorageError(RuntimeError):
    """Ошибка открытия или первоначальной настройки базы."""


class Database:
    def __init__(self, path, *, seed=True):
        self.path = Path(path)
        try:
            self.path.parent.mkdir(parents=True, exist_ok=True)
            with self.connect() as conn:
                conn.executescript(SCHEMA)
                conn.execute("BEGIN IMMEDIATE")
                first_seed = conn.execute(
                    "INSERT OR IGNORE INTO app_meta (key) VALUES ('demo_seed_done')"
                ).rowcount
                if seed and first_seed and not conn.execute("SELECT id FROM equipment LIMIT 1").fetchone():
                    self._seed(conn)
        except (sqlite3.Error, OSError) as exc:
            raise StorageError(
                f"Не удалось открыть SQLite: {self.path}. "
                "Проверьте доступ к файлу и его целостность. База не была удалена."
            ) from exc

    @contextmanager
    def connect(self):
        conn = sqlite3.connect(self.path, timeout=5)
        try:
            conn.row_factory = sqlite3.Row
            conn.execute("PRAGMA foreign_keys = ON")
            with conn:
                yield conn
        finally:
            conn.close()

    @staticmethod
    def _seed(conn):
        conn.executemany(
            "INSERT INTO equipment (number, name, status, hours) VALUES (?, ?, ?, ?)",
            [(number, name, STATUSES[status], hours) for number, name, status, hours in SEED_EQUIPMENT],
        )
        conn.executemany(
            """INSERT INTO maintenance (equipment_id, date, kind, cost, note)
               VALUES ((SELECT id FROM equipment WHERE number = ?), ?, ?, ?, ?)""",
            SEED_MAINTENANCE,
        )
