import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

// The instrument: its lasers and the bandpass filter of each detector behind
// them. Retuning a laser or filter carries its dyes along.
Popup {
    id: popup
    modal: true
    focus: true
    padding: 0
    Material.theme: theme.light ? Material.Light : Material.Dark
    Material.accent: theme.accent
    Material.background: theme.background
    Material.foreground: theme.foreground
    Material.roundedScale: theme.radius
    Overlay.modal: Rectangle { color: Qt.rgba(0, 0, 0, theme.light ? 0.35 : 0.6) }

    background: Rectangle {
        color: win.surface
        radius: theme.radius
        border.color: win.line
    }

    contentItem: ColumnLayout {
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 16
            Label {
                text: qsTr("Instrument")
                font.bold: true
                font.pixelSize: 17
                color: win.textColor
                Layout.fillWidth: true
            }
            ComboBox {
                id: presetBox
                Layout.preferredWidth: 300
                model: backend.presets
                displayText: qsTr("Start from a preset…")
                Material.roundedScale: theme.radius
                delegate: ItemDelegate {
                    width: presetBox.width
                    contentItem: ColumnLayout {
                        spacing: 0
                        Label { text: win.presetName(modelData.id); color: win.textColor }
                        Label { text: modelData.lasers + " nm"; color: win.muted; font.pixelSize: 12 }
                    }
                    onClicked: backend.applyPreset(modelData.id)
                }
            }
            ToolButton { text: "×"; onClicked: popup.close(); Material.roundedScale: theme.radius }
        }

        ScrollView {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth

            ColumnLayout {
                width: scroll.availableWidth
                spacing: 12

                // Counted by number, not by the list itself, so stepping a
                // spin box doesn't rebuild the row it lives in.
                Repeater {
                    model: backend.lasers.length
                    Rectangle {
                        id: card
                        readonly property int laser: index
                        readonly property var info: backend.lasers[index] || ({ nm: 0, color: "#ffffff", filters: [] })
                        // The backend hands colors over as hex strings.
                        readonly property color tint: info.color
                        Layout.fillWidth: true
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        implicitHeight: cardColumn.implicitHeight + 24
                        color: theme.light ? theme.colors.dark_background : theme.colors.lighter_background
                        radius: theme.radius
                        border.color: Qt.rgba(card.tint.r, card.tint.g, card.tint.b, 0.35)

                        ColumnLayout {
                            id: cardColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 12
                            spacing: 6

                            RowLayout {
                                spacing: 10
                                Rectangle { implicitWidth: 14; implicitHeight: 14; radius: 7; color: card.info.color }
                                Label { text: qsTr("Laser"); color: win.textColor; font.bold: true }
                                CompactSpinBox {
                                    from: 300; to: 900
                                    editable: true
                                    value: card.info.nm
                                    onValueModified: backend.setLaser(card.laser, value)
                                }
                                Label { text: "nm"; color: win.muted }
                                Item { Layout.fillWidth: true }
                                Button {
                                    flat: true
                                    text: qsTr("Remove laser")
                                    onClicked: backend.removeLaser(card.laser)
                                    Material.roundedScale: theme.radius
                                }
                            }

                            Repeater {
                                model: card.info.filters.length
                                RowLayout {
                                    readonly property var filter: card.info.filters[index] || ({ center: 0, width: 0, color: "#ffffff" })
                                    readonly property int filterIndex: index
                                    spacing: 8
                                    Item { implicitWidth: 24 }
                                    Rectangle { implicitWidth: 10; implicitHeight: 10; radius: 5; color: filter.color }
                                    Label { text: qsTr("Filter"); color: win.textColor; Layout.preferredWidth: 56 }
                                    CompactSpinBox {
                                        from: 300; to: 900
                                        editable: true
                                        value: filter.center
                                        onValueModified: backend.setFilter(card.laser, filterIndex, value, filter.width)
                                    }
                                    Label { text: "/"; color: win.muted }
                                    CompactSpinBox {
                                        from: 1; to: 300
                                        editable: true
                                        value: filter.width
                                        onValueModified: backend.setFilter(card.laser, filterIndex, filter.center, value)
                                    }
                                    Item { Layout.fillWidth: true }
                                    ToolButton {
                                        text: "×"
                                        onClicked: backend.removeFilter(card.laser, filterIndex)
                                        Material.roundedScale: theme.radius
                                        ToolTip.visible: hovered
                                        ToolTip.delay: 500
                                        ToolTip.text: qsTr("Remove filter")
                                    }
                                }
                            }

                            Button {
                                flat: true
                                text: qsTr("Add filter")
                                onClicked: backend.addFilter(card.laser)
                                Material.roundedScale: theme.radius
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.leftMargin: 16
                    Layout.bottomMargin: 16
                    spacing: 10
                    CompactSpinBox {
                        id: newLaser
                        from: 300; to: 900
                        editable: true
                        value: 561
                    }
                    Label { text: "nm"; color: win.muted }
                    Button {
                        text: qsTr("Add laser")
                        highlighted: true
                        onClicked: backend.addLaser(newLaser.value)
                        Material.roundedScale: theme.radius
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.margins: 12
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: win.faint
            font.pixelSize: 12
            text: qsTr("Filters are bandpass, written center/width: 530/30 passes 515 to 545 nm.")
        }
    }
}
