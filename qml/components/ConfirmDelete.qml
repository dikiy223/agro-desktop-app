import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: dialog

    property int recordId: 0
    property string description: ""

    signal confirmed()

    title: "Подтверждение удаления"
    modal: true
    width: 410
    padding: 20

    anchors.centerIn: Overlay.overlay

    background: Rectangle {
        color: "#F4F7F4"
        radius: 12
        border.color: "#C9D9CB"
        border.width: 1
    }

    header: Label {
        text: dialog.title
        color: "#21452D"
        font.pixelSize: 19
        font.bold: true
        padding: 16
        bottomPadding: 8
    }

    contentItem: ColumnLayout {
        spacing: 16

        Label {
            Layout.fillWidth: true

            text: dialog.description
            color: "#263D2D"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignRight
            spacing: 8

            Button {
                text: "Отмена"

                contentItem: Text {
                    text: parent.text
                    color: "#285C3B"
                    font.pixelSize: 13

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    radius: 7
                    color: parent.down ? "#D5E6D8" : "#EAF2EB"
                    border.color: "#C8D9CC"
                }

                onClicked: dialog.close()
            }

            Button {
                text: "Удалить"

                contentItem: Text {
                    text: parent.text
                    color: "#FFFFFF"
                    font.pixelSize: 13
                    font.bold: true

                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    radius: 7
                    color: parent.down ? "#A52D2D" : "#C74646"
                }

                onClicked: {
                    dialog.confirmed()
                    dialog.close()
                }
            }
        }
    }
}