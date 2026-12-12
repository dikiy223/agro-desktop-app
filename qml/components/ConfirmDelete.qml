import QtQuick
import QtQuick.Controls

Dialog {
    id: confirmation
    property string description
    signal confirmed()
    title: "Подтвердите удаление"
    modal: true
    width: 350
    anchors.centerIn: Overlay.overlay
    standardButtons: Dialog.Yes | Dialog.No
    onAccepted: confirmed()
    Component.onCompleted: {
        standardButton(Dialog.Yes).text = "Удалить"
        standardButton(Dialog.No).text = "Отмена"
    }
    contentItem: Label {
        text: confirmation.description
        wrapMode: Text.WordWrap
    }
}
