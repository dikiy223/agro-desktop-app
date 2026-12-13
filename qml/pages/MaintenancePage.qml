import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: page
    objectName: "maintenancePage"

    function openEditor(row) {
        editor.recordId = row ? row.id : 0

        editorEquipment.currentIndex = row
            ? backend.equipmentChoices.findIndex(
                choice => choice.id === row.equipment_id
              )
            : 0

        dateField.text = row
            ? row.date
            : Qt.formatDate(new Date(), "yyyy-MM-dd")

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

        // Описание раздела
        Label {
            Layout.fillWidth: true

            text: "Журнал работ и расходов по каждой машине"

            color: "#21452D"
            font.pixelSize: 26
            font.bold: true

            wrapMode: Text.WordWrap
        }

        // Фильтр и добавление записи
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ComboBox {
                id: filter
                property int selectedEquipment: 0

                objectName: "maintenanceEquipmentFilter"
                Layout.preferredWidth: 250

                model: [
                    { "id": 0, "label": "Вся техника" }
                ].concat(backend.equipmentChoices)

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

            Item {
                Layout.fillWidth: true
            }

            Button {
                objectName: "addMaintenanceButton"

                text: "+ Добавить запись"
                enabled: backend.equipmentChoices.length > 0

                onClicked: page.openEditor(null)
            }
        }

        // Список записей технического обслуживания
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

                text: backend.equipmentChoices.length > 0
                    ? "Нет записей ТО"
                    : "Сначала добавьте технику в каталог"

                visible: maintenance.count === 0

                color: "#526257"
                font.pixelSize: 15
            }

            delegate: Frame {
                required property var modelData

                width: ListView.view.width - 12
                padding: 12

                background: Rectangle {
                    radius: 8
                    color: "#FFFFFF"
                    border.color: "#DCE6DD"
                    border.width: 1
                }

                RowLayout {
                    anchors.fill: parent
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Label {
                            Layout.fillWidth: true

                            text: modelData.kind
                            font.bold: true
                            font.pixelSize: 14
                            color: "#263D2D"

                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true

                            text: modelData.equipment_name
                                  + " · " + modelData.date

                            color: "#526257"
                            font.pixelSize: 13

                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true

                            visible: text !== ""
                            text: modelData.note

                            wrapMode: Text.WrapAnywhere
                            color: "#526257"
                            font.pixelSize: 13
                        }
                    }

                    Label {
                        text: Number(modelData.cost).toLocaleString(
                            Qt.locale("ru_RU"), "f", 2
                        ) + " ₽"

                        color: "#285C3B"
                        font.bold: true
                    }

                    // Зелёная кнопка изменения
                    Button {
                        text: "Изменить"

                        contentItem: Text {
                            text: parent.text
                            color: "#285C3B"
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: 6
                            color: parent.down ? "#D5E6D8" : "#EAF2EB"
                            border.color: "#C8D9CC"
                        }

                        onClicked: page.openEditor(modelData)
                    }

                    // Красная кнопка удаления
                    Button {
                        text: "Удалить"

                        contentItem: Text {
                            text: parent.text
                            color: "#FFFFFF"
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: 6
                            color: parent.down ? "#A52D2D" : "#C74646"
                        }

                        onClicked: {
                            remove.recordId = modelData.id

                            remove.description =
                                "Удалить запись о работе «"
                                + modelData.kind + "»?"

                            remove.open()
                        }
                    }
                }
            }
        }
    }

    // Окно добавления и редактирования записи
    Dialog {
        id: editor
        objectName: "maintenanceEditor"

        property int recordId: 0
        property bool submitted: false

        title: recordId
            ? "Редактирование записи ТО"
            : "Новая запись ТО"

        width: 430
        modal: true

        anchors.centerIn: Overlay.overlay

        padding: 20

        background: Rectangle {
            color: "#F4F7F4"
            radius: 12
            border.color: "#C9D9CB"
            border.width: 1
        }

        header: Label {
            text: editor.title
            color: "#21452D"
            font.pixelSize: 19
            font.bold: true
            padding: 16
            bottomPadding: 8
        }

        contentItem: ColumnLayout {
            spacing: 8

            Label {
                text: "Техника"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            ComboBox {
                id: editorEquipment
                objectName: "maintenanceEquipmentField"

                Layout.fillWidth: true

                model: backend.equipmentChoices
                textRole: "label"
                valueRole: "id"

                palette.text: "#263D2D"
                palette.buttonText: "#263D2D"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: "#B8CCBA"
                    border.width: 1
                }
            }

            Label {
                text: "Дата (ГГГГ-ММ-ДД)"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            TextField {
                id: dateField
                objectName: "maintenanceDateField"

                Layout.fillWidth: true

                color: "#263D2D"
                placeholderTextColor: "#89978C"
                selectionColor: "#347648"
                selectedTextColor: "#FFFFFF"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: dateField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: dateField.activeFocus ? 2 : 1
                }
            }

            Label {
                text: "Вид работ"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            TextField {
                id: kindField
                objectName: "maintenanceKindField"

                Layout.fillWidth: true

                color: "#263D2D"
                placeholderTextColor: "#89978C"
                selectionColor: "#347648"
                selectedTextColor: "#FFFFFF"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: kindField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: kindField.activeFocus ? 2 : 1
                }
            }

            Label {
                text: "Стоимость, ₽"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            TextField {
                id: costField
                objectName: "maintenanceCostField"

                Layout.fillWidth: true

                placeholderText: "Например, 2500"
                color: "#263D2D"
                placeholderTextColor: "#89978C"
                selectionColor: "#347648"
                selectedTextColor: "#FFFFFF"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: costField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: costField.activeFocus ? 2 : 1
                }
            }

            Label {
                text: "Примечание"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            TextArea {
                id: noteField
                objectName: "maintenanceNoteField"

                Layout.fillWidth: true
                Layout.preferredHeight: 75

                wrapMode: TextEdit.Wrap

                color: "#263D2D"
                placeholderTextColor: "#89978C"
                selectionColor: "#347648"
                selectedTextColor: "#FFFFFF"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: noteField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: noteField.activeFocus ? 2 : 1
                }
            }

            StatusNotice {
                Layout.fillWidth: true

                message: editor.submitted && backend.hasError
                    ? backend.message : ""

                isError: true
            }

            RowLayout {
                Layout.alignment: Qt.AlignRight
                Layout.topMargin: 8

                Button {
                    text: "Отмена"
                    onClicked: editor.close()
                }

                Button {
                    text: "Сохранить"
                    objectName: "saveMaintenanceButton"

                    onClicked: {
                        editor.submitted = true

                        if (backend.saveMaintenance(
                            editor.recordId,
                            editorEquipment.currentValue || 0,
                            dateField.text,
                            kindField.text,
                            costField.text,
                            noteField.text
                        )) {
                            editor.close()
                        }
                    }
                }
            }
        }
    }

    // Подтверждение удаления
    ConfirmDelete {
        id: remove

        property int recordId

        onConfirmed: backend.deleteMaintenance(recordId)
    }
}