import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    objectName: "analyticsPage"

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // Описание раздела вместо дублирующего заголовка
        Label {
            Layout.fillWidth: true

            text: "Сводка по всему парку техники и журналу ТО"

            color: "#21452D"
            font.pixelSize: 26
            font.bold: true

            wrapMode: Text.WordWrap
        }

        GridLayout {
            Layout.fillWidth: true

            columns: 3
            rowSpacing: 10
            columnSpacing: 10

            MetricCard {
                title: "Всего техники"
                value: String(backend.summary.total || 0)
            }

            MetricCard {
                title: "Исправна"
                value: String(backend.summary.ready || 0)
            }

            MetricCard {
                title: "В эксплуатации"
                value: String(backend.summary.inUse || 0)
            }

            MetricCard {
                title: "На ремонте"
                value: String(backend.summary.repair || 0)
            }

            MetricCard {
                title: "Записей ТО"
                value: String(backend.summary.maintenanceCount || 0)
            }

            MetricCard {
                title: "Расходы на ТО"
                value: Number(backend.summary.maintenanceCost || 0).toLocaleString(Qt.locale("ru_RU"), "f", 2) + " ₽"
            }
        }

        Label {
            text: "Доля техники в эксплуатации: " +
                  Number(backend.summary.inUsePercent || 0).toLocaleString(Qt.locale("ru_RU"), "f", 1) + " %"

            font.bold: true
            font.pixelSize: 14
            color: "#263D2D"
        }

        ProgressBar {
            objectName: "useShareBar"

            Layout.fillWidth: true

            from: 0
            to: 100
            value: backend.summary.inUsePercent || 0
        }

        Item {
            Layout.fillHeight: true
        }
    }
}