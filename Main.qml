import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

ApplicationWindow {
    id: window
    width: 1060
    height: 760
    minimumWidth: 1000
    minimumHeight: 700
    visible: true
    title: "Smart Parking System"
    color: bg
    font.family: "Segoe UI"
    font.capitalization: Font.MixedCase

    Material.theme: Material.Dark
    Material.accent: accent
    Material.primary: accent

    property color bg: "#0F1115"
    property color card: "#171A21"
    property color cardAlt: "#1E222B"
    property color line: "#272C36"
    property color muted: "#8B94A7"
    property color accent: "#7C9CFF"
    property color green: "#3DDC97"
    property color red: "#FF6B7A"
    property color amber: "#FFB547"

    property int totalSlots: 0
    property int feePlan: 0
    property string selectedPlate: ""

    component Card: Rectangle {
        color: window.card
        radius: 18
        border.color: window.line
    }

    component Title: Label {
        font.pixelSize: 15
        font.weight: Font.DemiBold
        color: "white"
    }

    component Hint: Label {
        font.pixelSize: 12
        color: window.muted
    }

    component StatTile: Card {
        id: tile
        property string label
        property string value
        property color tint: "white"
        implicitWidth: 132
        implicitHeight: 76
        Rectangle {
            width: 4; height: 34; radius: 2
            color: tile.tint
            anchors.left: parent.left; anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
        }
        Column {
            anchors.left: parent.left; anchors.leftMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            Label { text: tile.label; color: window.muted; font.pixelSize: 12 }
            Label { text: tile.value; color: "white"; font.pixelSize: 26; font.weight: Font.Bold }
        }
    }

    component OptionTile: Rectangle {
        id: opt
        property string name
        property string price
        property bool selected: false
        signal picked()
        Layout.fillWidth: true
        implicitHeight: 62
        radius: 12
        color: selected ? Qt.rgba(0.49, 0.61, 1, 0.14) : window.cardAlt
        border.color: selected ? window.accent : window.line
        border.width: selected ? 2 : 1
        Behavior on color { ColorAnimation { duration: 120 } }
        Column {
            anchors.centerIn: parent
            spacing: 2
            Label { text: opt.name; color: "white"; font.pixelSize: 14; font.weight: Font.DemiBold
                    anchors.horizontalCenter: parent.horizontalCenter }
            Label { text: opt.price; color: opt.selected ? window.accent : window.muted; font.pixelSize: 12
                    anchors.horizontalCenter: parent.horizontalCenter }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: opt.picked() }
    }

    component Chip: Rectangle {
        id: chip
        property string name
        property string price
        property bool checked: false
        Layout.fillWidth: true
        implicitHeight: 44
        radius: 12
        color: checked ? Qt.rgba(0.24, 0.86, 0.59, 0.12) : window.cardAlt
        border.color: checked ? window.green : window.line
        border.width: checked ? 2 : 1
        Behavior on color { ColorAnimation { duration: 120 } }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12; anchors.rightMargin: 12
            spacing: 8
            Rectangle {
                implicitWidth: 18; implicitHeight: 18; radius: 9
                color: chip.checked ? window.green : "transparent"
                border.color: chip.checked ? window.green : window.muted
                border.width: 2
                Label { anchors.centerIn: parent; text: "✓"; color: window.bg; font.pixelSize: 11
                        font.bold: true; visible: chip.checked }
            }
            Label { text: chip.name; color: "white"; font.pixelSize: 13; Layout.fillWidth: true }
            Label { text: chip.price; color: chip.checked ? window.green : window.muted; font.pixelSize: 13 }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: chip.checked = !chip.checked }
    }

    // error and receipt popup
    Dialog {
        id: msgDialog
        anchors.centerIn: parent
        modal: true
        width: 360
        standardButtons: Dialog.Ok
        Overlay.modal: Rectangle { color: "#B3000000" }
        Material.background: window.cardAlt
        Label {
            id: msgText
            width: parent.width
            wrapMode: Text.Wrap
            font.pixelSize: 14
            lineHeight: 1.3
        }
    }

    Connections {
        target: backend
        function onMessage(title, text) {
            msgDialog.title = title
            msgText.text = text
            msgDialog.open()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 16

        // header
        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Column {
                spacing: 2
                Label { text: "Smart Parking"; color: "white"; font.pixelSize: 28; font.weight: Font.Bold }
                Hint { text: "Strategy · Decorator · Observer" }
            }
            Item { Layout.fillWidth: true }
            Card {   // setup (before start)
                visible: !backend.started
                implicitHeight: 76
                implicitWidth: setupRow.implicitWidth + 32
                RowLayout {
                    id: setupRow
                    anchors.centerIn: parent
                    spacing: 10
                    Hint { text: "Slots"; font.pixelSize: 13 }
                    SpinBox { id: slotsBox; from: 1; to: 40; value: 6; editable: true }
                    Button {
                        text: "Start"
                        highlighted: true
                        onClicked: {
                            window.totalSlots = slotsBox.value
                            backend.start(slotsBox.value)
                        }
                    }
                }
            }
            StatTile { label: "Free slots"; value: backend.started ? backend.freeSlots : "–"; tint: window.green }
            StatTile { label: "Parked"; value: backend.parkedCars.length; tint: window.accent }
            StatTile { label: "Waiting"; value: backend.waiting; tint: window.amber }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            Card {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 12

                    Title { text: "Park a car" }
                    RowLayout {
                        spacing: 10
                        TextField {
                            id: plateField
                            Layout.fillWidth: true
                            placeholderText: "Car plate, e.g. ABC123"
                            onAccepted: parkBtn.clicked()
                        }
                        Button {
                            id: parkBtn
                            text: "Park"
                            highlighted: true
                            onClicked: {
                                backend.parkCar(plateField.text)
                                plateField.text = ""
                            }
                        }
                    }

                    RowLayout {
                        Layout.topMargin: 6
                        Title { text: "Lot" }
                        Item { Layout.fillWidth: true }
                        Rectangle { implicitWidth: 10; implicitHeight: 10; radius: 3; color: window.green }
                        Hint { text: "Free" }
                        Rectangle { implicitWidth: 10; implicitHeight: 10; radius: 3; color: window.red; Layout.leftMargin: 8 }
                        Hint { text: "Taken" }
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 8
                        Repeater {
                            model: window.totalSlots
                            Rectangle {
                                property bool taken: index < window.totalSlots - backend.freeSlots
                                width: 44; height: 56; radius: 10
                                color: taken ? Qt.rgba(1, 0.42, 0.48, 0.15) : Qt.rgba(0.24, 0.86, 0.59, 0.12)
                                border.color: taken ? window.red : window.green
                                Behavior on color { ColorAnimation { duration: 200 } }
                                Label {
                                    anchors.centerIn: parent
                                    text: "P" + (index + 1)
                                    color: parent.taken ? window.red : window.green
                                    font.pixelSize: 12; font.weight: Font.DemiBold
                                }
                            }
                        }
                    }
                    Hint { text: "Press Start to open the lot"; visible: !backend.started }

                    Title { text: "Parked cars"; Layout.topMargin: 6 }
                    ListView {
                        id: carsList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 6
                        model: backend.parkedCars
                        delegate: Rectangle {
                            id: row
                            width: ListView.view.width
                            height: 46
                            radius: 12
                            property bool sel: modelData === window.selectedPlate
                            color: sel ? Qt.rgba(0.49, 0.61, 1, 0.14) : window.cardAlt
                            border.color: sel ? window.accent : "transparent"
                            border.width: sel ? 2 : 0
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14; anchors.rightMargin: 14
                                Label { text: "🚗"; font.pixelSize: 16 }
                                Label { text: modelData; color: "white"; font.pixelSize: 14
                                        font.weight: Font.DemiBold; Layout.fillWidth: true }
                                Label { text: row.sel ? "Selected" : "Parked"
                                        color: row.sel ? window.accent : window.green; font.pixelSize: 12 }
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: window.selectedPlate = modelData }
                        }
                        Hint {
                            anchors.centerIn: parent
                            text: "No cars yet"
                            visible: carsList.count === 0
                        }
                    }
                }
            }

            Card {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 12

                    RowLayout {
                        Title { text: "Checkout" }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            radius: 10
                            implicitHeight: 26
                            implicitWidth: selLabel.implicitWidth + 20
                            color: window.cardAlt
                            Label {
                                id: selLabel
                                anchors.centerIn: parent
                                text: window.selectedPlate !== "" ? window.selectedPlate : "Pick a car from the list"
                                color: window.selectedPlate !== "" ? window.accent : window.muted
                                font.pixelSize: 12
                            }
                        }
                    }

                    RowLayout {
                        Hint { text: "Hours parked"; Layout.fillWidth: true; font.pixelSize: 13 }
                        SpinBox { id: hoursBox; from: 1; to: 720; value: 1; editable: true }
                    }

                    Hint { text: "Fee type"; font.pixelSize: 13 }
                    RowLayout {
                        spacing: 10
                        OptionTile { name: "Hourly"; price: "20 EGP / hr";  selected: window.feePlan === 0; onPicked: window.feePlan = 0 }
                        OptionTile { name: "Daily";  price: "150 EGP / day"; selected: window.feePlan === 1; onPicked: window.feePlan = 1 }
                        OptionTile { name: "VIP";    price: "50 EGP / hr";  selected: window.feePlan === 2; onPicked: window.feePlan = 2 }
                    }

                    Hint { text: "Extra services"; font.pixelSize: 13 }
                    RowLayout {
                        spacing: 10
                        Chip { id: washChip; name: "Car Wash"; price: "+60" }
                        Chip { id: evChip; name: "EV Charge"; price: "+80" }
                        Chip { id: reservedChip; name: "Reserved"; price: "+30" }
                    }

                    Item { Layout.fillHeight: true }

                    Button {
                        Layout.fillWidth: true
                        implicitHeight: 48
                        text: "Leave && Pay"
                        highlighted: true
                        font.pixelSize: 15
                        onClicked: {
                            // look the index up by plate, list positions shift when cars leave
                            var index = backend.parkedCars.indexOf(window.selectedPlate)
                            backend.leaveCar(index, hoursBox.value, window.feePlan,
                                             washChip.checked, evChip.checked, reservedChip.checked)
                            if (index < 0)
                                return
                            window.selectedPlate = ""
                            washChip.checked = false
                            evChip.checked = false
                            reservedChip.checked = false
                        }
                    }
                }
            }
        }

        // activity log
        Card {
            Layout.fillWidth: true
            Layout.preferredHeight: 140
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8
                RowLayout {
                    Title { text: "Activity" }
                    Hint { text: "Observer notifications" }
                }
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    TextArea {
                        readOnly: true
                        text: backend.log
                        color: "#C9D1E0"
                        font.family: "Consolas"
                        font.pixelSize: 13
                        wrapMode: Text.Wrap
                        background: Rectangle { color: window.bg; radius: 10 }
                        padding: 10
                        onTextChanged: cursorPosition = length   // scroll to bottom
                    }
                }
            }
        }
    }
}
