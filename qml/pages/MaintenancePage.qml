import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: page
    objectName: "maintenancePage"

    function openEditor(row) {
        editor.recordId = row ? row.id : 0
        editorEquipment.currentIndex = row ? backend.equipmentChoices.findIndex(choice => choice.id === row.equipment_id) : 0
        dateField.text = row ? row.date : Qt.formatDate(new Date(), "yyyy-MM-dd")
        kindField.text = row ? row.kind : ""
        costField.text = row ? String(row.cost) : ""
        noteField.text = row ? row.note : ""
        editor.submitted = false
        editor.open()
        kindField.forceActiveFocus()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12
        SectionHeader {
            Layout.fillWidth: true
            title: "Техническое обслуживание"
            subtitle: "Журнал работ и расходов по каждой машине"
        }
        RowLayout {
            Layout.fillWidth: true
            ComboBox {
                id: filter
                property int selectedEquipment: 0
                objectName: "maintenanceEquipmentFilter"
                Layout.preferredWidth: 250
                model: [{ "id": 0, "label": "Вся техника" }].concat(backend.equipmentChoices)
                textRole: "label"
                valueRole: "id"
                onActivated: {
                    selectedEquipment = currentValue || 0
                    backend.setMaintenanceFilter(selectedEquipment)
                }
                onModelChanged: Qt.callLater(restoreSelection)

                function restoreSelection() {
                    const index = indexOfValue(selectedEquipment)
                    if (index >= 0) {
                        currentIndex = index
                    } else {
                        selectedEquipment = 0
                        currentIndex = 0
                    }
                }
            }
            Item { Layout.fillWidth: true }
            Button {
                objectName: "addMaintenanceButton"
                text: "+ Добавить запись"
                enabled: backend.equipmentChoices.length > 0
                onClicked: page.openEditor(null)
            }
        }
        ListView {
            id: maintenance
            objectName: "maintenanceList"
            model: backend.maintenanceRows
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            ScrollBar.vertical: ScrollBar {}
            Label {
                anchors.centerIn: parent
                text: backend.equipmentChoices.length > 0 ? "Нет записей ТО" : "Сначала добавьте технику в каталог"
                visible: maintenance.count === 0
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
                        Label { Layout.fillWidth: true; text: modelData.kind; font.bold: true; elide: Text.ElideRight }
                        Label { Layout.fillWidth: true; text: modelData.equipment_name + " · " + modelData.date; color: "#526257"; elide: Text.ElideRight }
                        Label { Layout.fillWidth: true; visible: text !== ""; text: modelData.note; wrapMode: Text.WrapAnywhere; color: "#526257" }
                    }
                    Label { text: Number(modelData.cost).toLocaleString(Qt.locale("ru_RU"), "f", 2) + " ₽" }
                    Button { text: "Изменить"; onClicked: page.openEditor(modelData) }
                    Button {
                        text: "Удалить"
                        onClicked: {
                            remove.recordId = modelData.id
                            remove.description = "Удалить запись о работе «" + modelData.kind + "»?"
                            remove.open()
                        }
                    }
                }
            }
        }
    }

    Dialog {
        id: editor
        objectName: "maintenanceEditor"
        property int recordId: 0
        property bool submitted: false
        title: recordId ? "Редактирование записи ТО" : "Новая запись ТО"
        width: 430
        modal: true
        anchors.centerIn: Overlay.overlay
        contentItem: ColumnLayout {
            spacing: 8
            Label { text: "Техника" }
            ComboBox {
                id: editorEquipment
                objectName: "maintenanceEquipmentField"
                Layout.fillWidth: true
                model: backend.equipmentChoices
                textRole: "label"
                valueRole: "id"
            }
            Label { text: "Дата (ГГГГ-ММ-ДД)" }
            TextField { id: dateField; objectName: "maintenanceDateField"; Layout.fillWidth: true }
            Label { text: "Вид работ" }
            TextField { id: kindField; objectName: "maintenanceKindField"; Layout.fillWidth: true }
            Label { text: "Стоимость, ₽" }
            TextField { id: costField; objectName: "maintenanceCostField"; Layout.fillWidth: true; placeholderText: "Например, 2500" }
            Label { text: "Примечание" }
            TextArea { id: noteField; objectName: "maintenanceNoteField"; Layout.fillWidth: true; Layout.preferredHeight: 55; wrapMode: TextEdit.Wrap }
            StatusNotice { message: editor.submitted && backend.hasError ? backend.message : ""; isError: true }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                Button { text: "Отмена"; onClicked: editor.close() }
                Button {
                    text: "Сохранить"
                    objectName: "saveMaintenanceButton"
                    onClicked: {
                        editor.submitted = true
                        if (backend.saveMaintenance(editor.recordId, editorEquipment.currentValue || 0, dateField.text, kindField.text, costField.text, noteField.text))
                            editor.close()
                    }
                }
            }
        }
    }
    ConfirmDelete {
        id: remove
        property int recordId
        onConfirmed: backend.deleteMaintenance(recordId)
    }
}
