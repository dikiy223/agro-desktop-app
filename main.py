import argparse
import sys
from pathlib import Path

from PySide6.QtCore import QUrl, QTimer
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

ROOT = Path(__file__).resolve().parent


def main():
    parser = argparse.ArgumentParser(description="АгроПарк: учёт техники")
    parser.add_argument("--db", type=Path, default=ROOT / "data" / "agro.sqlite3")
    parser.add_argument("--smoke", action="store_true", help=argparse.SUPPRESS)
    args = parser.parse_args()
    app = QGuiApplication([sys.argv[0]])
    app.setApplicationName("АгроПарк")
    engine = QQmlApplicationEngine()
    final_ui = ROOT / "qml" / "Main.qml"
    startup = ROOT / "qml" / "Startup.qml"
    engine.rootContext().setContextProperty("startupError", "")
    if final_ui.exists():
        from src.controllers.app_controller import AppController
        from src.storage.database import Database, StorageError

        try:
            controller = AppController(Database(args.db))
        except StorageError as error:
            engine.rootContext().setContextProperty("startupError", str(error))
            engine.load(QUrl.fromLocalFile(str(startup)))
            if args.smoke or not engine.rootObjects():
                return 1
            return app.exec()
        engine.rootContext().setContextProperty("backend", controller)
        engine.load(QUrl.fromLocalFile(str(final_ui)))
    else:
        engine.load(QUrl.fromLocalFile(str(startup)))

    if not engine.rootObjects():
        return 1
    if args.smoke:
        QTimer.singleShot(200, app.quit)
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
