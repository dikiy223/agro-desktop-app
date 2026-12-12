import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Frame {
    property alias title: caption.text
    property alias value: reading.text
    Layout.fillWidth: true
    Layout.minimumWidth: 140
    padding: 18

    background: Rectangle {
        color: "white"
        radius: 10
        border.color: "#dce6dd"
    }

    Column {
        spacing: 7
        Label {
            id: caption
            color: "#526257"
        }
        Label {
            id: reading
            font.pixelSize: 22
            font.bold: true
            color: "#21452d"
        }
    }
}
