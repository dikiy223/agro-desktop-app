import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    property alias title: heading.text
    property alias subtitle: description.text
    spacing: 5
    Label {
        id: heading
        font.pixelSize: 28
        font.bold: true
    }
    Label {
        id: description
        color: "#526257"
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }
}
