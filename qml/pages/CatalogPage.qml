import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: page
    objectName: "catalogPage"
    readonly property var statuses: ["Исправна", "В эксплуатации", "На ремонте"]

    function openEditor(row) {
        editor.recordId = row ? row.id : 0
        numberField.text = row ? row.number : ""
        nameField.text = row ? row.name : ""
        statusField.currentIndex = row ? Math.max(0, statuses.indexOf(row.status)) : 0
        hoursField.text = row ? String(row.hours) : ""
        editor.submitted = false
        editor.open()
        numberField.forceActiveFocus()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12
        SectionHeader {
            Layout.fillWidth: true
            title: "Каталог техники"
            subtitle: "Инвентарные номера, состояние и наработка"
        }
        RowLayout {
            Layout.fillWidth: true
            TextField {
                id: search
                objectName: "equipmentSearch"
                Layout.fillWidth: true
                placeholderText: "Поиск по названию или номеру"
                onTextChanged: backend.setEquipmentFilter(text, statusFilter.currentIndex > 0 ? statusFilter.currentText : "")
            }
            ComboBox {
                id: statusFilter
                objectName: "equipmentStatusFilter"
                model: ["Все статусы"].concat(page.statuses)
                onActivated: backend.setEquipmentFilter(search.text, currentIndex > 0 ? currentText : "")
            }
            Button {
                objectName: "addEquipmentButton"
                text: "+ Добавить технику"
                onClicked: page.openEditor(null)
            }
        }
        ListView {
            id: catalog
            objectName: "equipmentList"
            model: backend.equipmentRows
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            ScrollBar.vertical: ScrollBar {}
            Label {
                anchors.centerIn: parent
                text: "Техника не найдена"
                visible: catalog.count === 0
                color: "#526257"
            }
            delegate: Frame {
                required property var modelData
                width: ListView.view.width - 12
                padding: 12
                background: Rectangle { radius: 8; color: "white"; border.color: "#dce6dd" }
                RowLayout {
                    anchors.fill: parent
                    ColumnLayout {
                        Layout.fillWidth: true
                        Label { Layout.fillWidth: true; text: modelData.name; font.bold: true; elide: Text.ElideRight }
                        Label { Layout.fillWidth: true; text: "№ " + modelData.number; elide: Text.ElideRight; color: "#526257" }
                    }
                    Label { text: modelData.status; Layout.preferredWidth: 118 }
                    Label { text: modelData.hours + " моточ."; Layout.preferredWidth: 95 }
                    Button { text: "Изменить"; onClicked: page.openEditor(modelData) }
                    Button {
                        text: "Удалить"
                        onClicked: {
                            remove.recordId = modelData.id
                            remove.description = "Удалить «" + modelData.name + "»? Все связанные записи ТО тоже будут удалены."
                            remove.open()
                        }
                    }
                }
            }
        }
    }
    Dialog {
        id: editor
        objectName: "equipmentEditor"
        property int recordId: 0
        property bool submitted: false
        title: recordId ? "Редактирование техники" : "Новая техника"
        width: 410
        modal: true
        anchors.centerIn: Overlay.overlay
        contentItem: ColumnLayout {
            spacing: 8
            Label { text: "Инвентарный номер" }
            TextField { id: numberField; objectName: "equipmentNumberField"; Layout.fillWidth: true }
            Label { text: "Название" }
            TextField { id: nameField; objectName: "equipmentNameField"; Layout.fillWidth: true }
            Label { text: "Состояние" }
            ComboBox { id: statusField; model: page.statuses; Layout.fillWidth: true }
            Label { text: "Наработка, моточасы" }
            TextField { id: hoursField; objectName: "equipmentHoursField"; Layout.fillWidth: true; placeholderText: "Например, 120" }
            StatusNotice { message: editor.submitted && backend.hasError ? backend.message : ""; isError: true }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                Button { text: "Отмена"; onClicked: editor.close() }
                Button {
                    text: "Сохранить"
                    objectName: "saveEquipmentButton"
                    onClicked: {
                        editor.submitted = true
                        if (backend.saveEquipment(editor.recordId, numberField.text, nameField.text, statusField.currentText, hoursField.text))
                            editor.close()
                    }
                }
            }
        }
    }
    ConfirmDelete {
        id: remove
        property int recordId
        onConfirmed: backend.deleteEquipment(recordId)
    }
}
