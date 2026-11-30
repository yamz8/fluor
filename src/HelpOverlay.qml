import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Every shortcut, shown with ?.
Rectangle {
    id: overlay
    signal dismissed()
    color: Qt.rgba(0, 0, 0, theme.light ? 0.35 : 0.72)

    readonly property var shortcuts: [
        ["Space", qsTr("Add a dye")],
        ["A", qsTr("Auto-assign every dye to a detector")],
        ["↑ ↓", qsTr("Select a dye")],
        ["← →", qsTr("Move the dye to the previous or next detector")],
        ["Enter", qsTr("Choose the dye's detector")],
        ["Delete", qsTr("Remove the dye")],
        ["1 – 9", qsTr("Show what one laser excites")],
        ["0", qsTr("Show every laser")],
        ["E", qsTr("Show or hide excitation curves")],
        ["I", qsTr("Edit the instrument")],
        ["Ctrl+Z", qsTr("Undo")],
        ["Ctrl+Shift+Z", qsTr("Redo")],
        ["Ctrl+N", qsTr("New panel")],
        ["Ctrl+O", qsTr("Open a panel")],
        ["Ctrl+S", qsTr("Save")],
        ["Ctrl+Shift+S", qsTr("Save as")],
        ["?", qsTr("Show or hide shortcuts")],
        ["Q", qsTr("Quit")]
    ]

    MouseArea { anchors.fill: parent; onClicked: overlay.dismissed() }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(overlay.width - 48, column.implicitWidth + 64)
        height: Math.min(overlay.height - 48, column.implicitHeight + 48)
        color: win.surface
        radius: theme.radius
        border.color: win.line

        // Anchors and layouts mirror; an explicit x would stay on the left in Arabic.
        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            Label {
                text: qsTr("Keyboard shortcuts")
                font.bold: true
                font.pixelSize: 17
                color: win.textColor
            }
            GridLayout {
                columns: 2
                columnSpacing: 28
                rowSpacing: 8
                Repeater {
                    model: overlay.shortcuts.length * 2
                    Label {
                        readonly property var pair: overlay.shortcuts[Math.floor(index / 2)]
                        text: index % 2 === 0 ? pair[0] : pair[1]
                        color: index % 2 === 0 ? theme.accent : win.textColor
                        font.bold: index % 2 === 0
                        font.family: index % 2 === 0 ? "monospace" : ""
                        wrapMode: Text.WordWrap
                        Layout.maximumWidth: index % 2 === 0 ? 160 : overlay.width - 220
                    }
                }
            }
        }
    }
}
