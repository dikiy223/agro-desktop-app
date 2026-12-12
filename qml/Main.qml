import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"
import "pages"

ApplicationWindow {
    id: window
    objectName: "mainWindow"
    title: "АгроУчёт · Парк техники"
    width: 1050
    height: 720
    minimumWidth: 770
    minimumHeight: 580
    visible: true
    color: "#f4f7f4"
    palette.highlight: "#347648"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Label {
                text: "АгроУчёт"
                color: "#21452d"
                font.pixelSize: 26
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            TabBar {
                id: tabs
                objectName: "navigationTabs"
                Layout.preferredWidth: 350
                TabButton { text: "Каталог"; objectName: "catalogTab" }
                TabButton { text: "ТО"; objectName: "maintenanceTab" }
                TabButton { text: "Аналитика"; objectName: "analyticsTab" }
            }
        }

        StatusNotice { message: backend.message; isError: backend.hasError }

        StackLayout {
            objectName: "pageStack"
            currentIndex: tabs.currentIndex
            Layout.fillWidth: true
            Layout.fillHeight: true
            CatalogPage {}
            MaintenancePage {}
            AnalyticsPage {}
        }
    }
}
