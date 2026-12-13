import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"
import "pages"

ApplicationWindow {
    id: window
    objectName: "mainWindow"

    title: "АгроПарк"

    width: 1050
    height: 720
    minimumWidth: 770
    minimumHeight: 580

    visible: true
    color: "#F4F7F4"

    palette.window: "#F4F7F4"
    palette.windowText: "#263D2D"
    palette.text: "#263D2D"
    palette.button: "#E5EDE6"
    palette.buttonText: "#263D2D"
    palette.base: "#FFFFFF"
    palette.alternateBase: "#EDF3EE"
    palette.highlight: "#347648"
    palette.highlightedText: "#FFFFFF"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        // Уведомления приложения
        StatusNotice {
            message: backend.message
            isError: backend.hasError
            Layout.fillWidth: true
        }

        // Навигация по разделам
        TabBar {
            id: tabs
            objectName: "navigationTabs"

            Layout.fillWidth: true
            Layout.preferredHeight: 48

            spacing: 8

            background: Rectangle {
                color: "transparent"
            }

            TabButton {
                text: "Каталог техники"
                objectName: "catalogTab"

                background: Rectangle {
                    radius: 8

                    color: parent.checked
                        ? "#DCEBDD"
                        : "#E8F0E9"

                    border.color: parent.checked
                        ? "#285C3B"
                        : "#C5D8C8"

                    border.width: parent.checked ? 2 : 1
                }

                contentItem: Text {
                    text: parent.text

                    color: parent.checked
                        ? "#21452D"
                        : "#526B58"

                    font.pixelSize: 14
                    font.bold: parent.checked

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }

            TabButton {
                text: "Техническое обслуживание"
                objectName: "maintenanceTab"

                background: Rectangle {
                    radius: 8

                    color: parent.checked
                        ? "#DCEBDD"
                        : "#E8F0E9"

                    border.color: parent.checked
                        ? "#285C3B"
                        : "#C5D8C8"

                    border.width: parent.checked ? 2 : 1
                }

                contentItem: Text {
                    text: parent.text

                    color: parent.checked
                        ? "#21452D"
                        : "#526B58"

                    font.pixelSize: 14
                    font.bold: parent.checked

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }

            TabButton {
                text: "Аналитика"
                objectName: "analyticsTab"

                background: Rectangle {
                    radius: 8

                    color: parent.checked
                        ? "#DCEBDD"
                        : "#E8F0E9"

                    border.color: parent.checked
                        ? "#285C3B"
                        : "#C5D8C8"

                    border.width: parent.checked ? 2 : 1
                }

                contentItem: Text {
                    text: parent.text

                    color: parent.checked
                        ? "#21452D"
                        : "#526B58"

                    font.pixelSize: 14
                    font.bold: parent.checked

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // Основные страницы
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