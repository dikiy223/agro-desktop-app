import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    visible: true
    width: 580
    height: 330
    title: "АгроПарк"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 28
        spacing: 15
        Label {
            text: startupError ? "Не удалось открыть базу" : "АгроПарк"
            font.pixelSize: 24
            font.bold: true
        }
        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: startupError || "Стартовое окно. Каталог, журнал ТО и аналитика появятся после объединения ветки интерфейса."
        }
        Item { Layout.fillHeight: true }
        Button {
            text: "Закрыть"
            onClicked: Qt.quit()
        }
    }
}
