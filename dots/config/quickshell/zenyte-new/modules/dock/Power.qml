import qs.services
import qs.modules.shared
import qs.modules.dock

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell

Rectangle {
    id: powerButton

    readonly property var entries: [
        {
            glyph: "󰒲",
            label: "Suspend",
            run: () => Quickshell.execDetached(["systemctl", "suspend"])
        },
        // TODO: Make a function that returns the login command depending on the wm
        {
            glyph: "󰍃",
            label: "Log out",
            run: () => Quickshell.execDetached(["hyprctl", "dispatch", "exit"])
        },
        {
            glyph: "󰤄",
            label: "Hibernate",
            run: () => Quickshell.execDetached(["systemctl", "hibernate"])
        },
        {
            separator: true
        },
        {
            glyph: "",
            label: "Windows 11",
            run: () => Quickshell.execDetached(["systemctl", "reboot", "--boot-loader-entry=auto-windows"])
        },
        {
            glyph: "󰜉",
            label: "Restart",
            run: () => Quickshell.execDetached(["reboot"])
        },
        {
            glyph: "󰐥",
            label: "Shutdown",
            run: () => Quickshell.execDetached(["shutdown", "now"])
        }
    ]

    color: powerHover.containsMouse ? Colors.md3.surface_container_high : Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    implicitWidth: text.width + 24

    StyledMouseArea {
        id: powerHover
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent

        onContainsMouseChanged: States.dockElementHovered = containsMouse

        onClicked: {
            if (menu.visible)
                menu.visible = false;
            else if (Date.now() - menu.closedAt > 150)
                menu.visible = true;
        }
    }
    PopupWindow {
        id: menu

        property double closedAt: 0
        readonly property int pad: 6
        readonly property int gap: 14

        anchor.item: powerButton
        anchor.edges: Config.bar.bottom ? Edges.Top : Edges.Bottom
        anchor.gravity: Config.bar.bottom ? Edges.Top : Edges.Bottom

        grabFocus: true

        implicitWidth: 200
        implicitHeight: column.implicitHeight + pad * 2 + gap
        color: "transparent"

        onVisibleChanged: {
            States.dockPopoutOpened = visible;
            if (!visible)
                closedAt = Date.now();
        }

        Rectangle {
            anchors.fill: parent

            anchors.topMargin: Config.bar.bottom ? 0 : menu.gap
            anchors.bottomMargin: Config.bar.bottom ? menu.gap : 0

            color: Colors.md3.surface
            border.width: 1
            border.color: Colors.md3.outline_variant
            radius: Config.style.rounding.small

            ColumnLayout {
                id: column

                anchors.fill: parent
                anchors.margins: menu.pad
                spacing: 2

                Repeater {
                    model: powerButton.entries

                    delegate: Item {
                        id: entry

                        required property var modelData
                        readonly property bool isSeparator: modelData.separator === true

                        Layout.fillWidth: true
                        implicitHeight: isSeparator ? 9 : 38

                        Rectangle {
                            visible: entry.isSeparator

                            anchors.centerIn: parent
                            width: parent.width - 12
                            height: 1
                            color: Colors.md3.outline_variant
                        }

                        MenuRow {
                            visible: !entry.isSeparator
                            anchors.fill: parent

                            glyph: entry.modelData.glyph ?? ""
                            label: entry.modelData.label ?? ""

                            onClicked: {
                                entry.modelData.run();
                                menu.visible = false;
                            }
                        }
                    }
                }
            }
        }
    }

    StyledText {
        id: text

        anchors.centerIn: parent

        text: "󰐥"
        font.pixelSize: Config.style.font.size.icon_medium
        color: Colors.md3.secondary
    }
}
