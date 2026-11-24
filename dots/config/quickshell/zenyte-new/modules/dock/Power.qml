import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell

Rectangle {
    id: powerButton

    color: powerHover.containsMouse ? Colors.md3.surface_container_high : Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    implicitWidth: text.width + 24

    StyledMouseArea {
        id: powerHover
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent

        onContainsMouseChanged: {
            States.dockElementHovered = containsMouse;
        }

        onClicked: {
            powerPopout.open = !powerPopout.open;
            States.dockPopoutOpened = powerPopout.open;
        }
    }

    StyledPopout {
        id: powerPopout
        target: powerButton
        bottom: Config.bar.bottom
        minWidth: 200

        cardColor: "transparent"

        padding: 10

        ColumnLayout {
            id: column
            spacing: 6

            StyledMenuEntry {
                icon: ""
                text: "Windows 11"

                onClicked: {
                    Quickshell.execDetached(["systemctl", "reboot", "--boot-loader-entry=auto-windows"]);
                }
            }

            StyledMenuEntry {
                icon: "󰜉"
                text: "Restart"

                onClicked: {
                    Quickshell.execDetached(["reboot"]);
                }
            }

            StyledMenuEntry {
                icon: "󰐥"
                text: "Shutdown"

                onClicked: {
                    Quickshell.execDetached(["shutdown", "now"]);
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
