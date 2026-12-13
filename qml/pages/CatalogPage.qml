import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: page
    objectName: "catalogPage"

    readonly property var statuses: [
        "Исправна",
        "В эксплуатации",
        "На ремонте"
    ]

    function openEditor(row) {
        editor.recordId = row ? row.id : 0
        numberField.text = row ? row.number : ""
        nameField.text = row ? row.name : ""
        statusField.currentIndex = row
            ? Math.max(0, statuses.indexOf(row.status))
            : 0
        hoursField.text = row ? String(row.hours) : ""
        editor.submitted = false
        editor.open()
        numberField.forceActiveFocus()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        Label {
            Layout.fillWidth: true
            text: "Инвентарные номера, состояние и наработка"
            color: "#21452D"
            font.pixelSize: 26
            font.bold: true
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            TextField {
                id: search
                objectName: "equipmentSearch"

                Layout.fillWidth: true

                placeholderText: "Поиск по названию или номеру"
                color: "#263D2D"
                placeholderTextColor: "#829186"
                font.pixelSize: 14
                selectByMouse: true

                background: Rectangle {
                    radius: 7
                    color: "#FFFFFF"
                    border.color: search.activeFocus
                        ? "#347648" : "#C8D9CC"
                    border.width: search.activeFocus ? 2 : 1
                }

                onTextChanged: backend.setEquipmentFilter(
                    text,
                    statusFilter.currentIndex > 0
                        ? statusFilter.currentText : ""
                )
            }

            ComboBox {
                id: statusFilter
                objectName: "equipmentStatusFilter"

                model: ["Все статусы"].concat(page.statuses)

                contentItem: Text {
                    leftPadding: 10
                    rightPadding: 25
                    text: statusFilter.displayText
                    color: "#263D2D"
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    radius: 7
                    color: "#FFFFFF"
                    border.color: "#C8D9CC"
                }

                onActivated: backend.setEquipmentFilter(
                    search.text,
                    currentIndex > 0 ? currentText : ""
                )
            }

            Button {
                objectName: "addEquipmentButton"
                text: "+ Добавить технику"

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
                    color: parent.down ? "#21452D" :
                           parent.hovered ? "#347648" : "#285C3B"
                }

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
                font.pixelSize: 16
            }

            delegate: Frame {
                required property var modelData

                width: ListView.view.width - 12
                padding: 12

                background: Rectangle {
                    radius: 9
                    color: "#FFFFFF"
                    border.color: "#D4E3D7"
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
                            text: modelData.name
                            font.bold: true
                            font.pixelSize: 15
                            color: "#263D2D"
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "№ " + modelData.number
                            font.pixelSize: 13
                            color: "#637568"
                            elide: Text.ElideRight
                        }
                    }

                    Label {
                        text: modelData.status
                        Layout.preferredWidth: 118
                        color: "#285C3B"
                        font.pixelSize: 13
                        font.bold: true
                    }

                    Label {
                        text: modelData.hours + " моточ."
                        Layout.preferredWidth: 95
                        color: "#526257"
                        font.pixelSize: 13
                    }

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
                                "Удалить «" + modelData.name +
                                "»? Все связанные записи ТО тоже будут удалены."
                            remove.open()
                        }
                    }
                }
            }
        }
    }

    // Окно добавления и редактирования техники
    Dialog {
        id: editor
        objectName: "equipmentEditor"

        property int recordId: 0
        property bool submitted: false

        title: recordId
            ? "Редактирование техники"
            : "Новая техника"

        width: 410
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
                text: "Инвентарный номер"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            TextField {
                id: numberField
                objectName: "equipmentNumberField"
                Layout.fillWidth: true

                color: "#263D2D"
                placeholderTextColor: "#89978C"
                selectionColor: "#347648"
                selectedTextColor: "#FFFFFF"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: numberField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: numberField.activeFocus ? 2 : 1
                }
            }

            Label {
                text: "Название"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            TextField {
                id: nameField
                objectName: "equipmentNameField"
                Layout.fillWidth: true

                color: "#263D2D"
                placeholderTextColor: "#89978C"
                selectionColor: "#347648"
                selectedTextColor: "#FFFFFF"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: nameField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: nameField.activeFocus ? 2 : 1
                }
            }

            Label {
                text: "Состояние"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            ComboBox {
                id: statusField
                model: page.statuses
                Layout.fillWidth: true

                contentItem: Text {
                    text: statusField.displayText
                    color: "#263D2D"
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                    rightPadding: 25
                }

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: statusField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: statusField.activeFocus ? 2 : 1
                }
            }

            Label {
                text: "Наработка, моточасы"
                color: "#263D2D"
                font.pixelSize: 13
                font.bold: true
            }

            TextField {
                id: hoursField
                objectName: "equipmentHoursField"
                Layout.fillWidth: true

                placeholderText: "Например, 120"
                color: "#263D2D"
                placeholderTextColor: "#89978C"
                selectionColor: "#347648"
                selectedTextColor: "#FFFFFF"

                background: Rectangle {
                    color: "#FFFFFF"
                    radius: 6
                    border.color: hoursField.activeFocus
                        ? "#347648" : "#B8CCBA"
                    border.width: hoursField.activeFocus ? 2 : 1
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
                    objectName: "saveEquipmentButton"

                    onClicked: {
                        editor.submitted = true

                        if (backend.saveEquipment(
                            editor.recordId,
                            numberField.text,
                            nameField.text,
                            statusField.currentText,
                            hoursField.text
                        )) {
                            editor.close()
                        }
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