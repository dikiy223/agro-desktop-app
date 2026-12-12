import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Frame {
    id: notice
    property string message
    property bool isError
    padding: 10
    visible: message.length > 0
    Layout.fillWidth: true
    background: Rectangle {
        radius: 6
        color: notice.isError ? "#fde8e5" : "#e2f2e7"
    }
    contentItem: Label {
        text: notice.message
        color: notice.isError ? "#9a201b" : "#245036"
        wrapMode: Text.WordWrap
    }
}
