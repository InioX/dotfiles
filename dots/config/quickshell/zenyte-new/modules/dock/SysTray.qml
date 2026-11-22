import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: root

    color: timeHover.containsMouse ? Colors.md3.surface_container_high : Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    property string batteryText: "󰂀  " + Battery.value * 100 + "% "
    property string volumetext: Pipewire.mutedSink ? "󰸈 " : "󰖀" + "  " + Pipewire.volumeSink + "% "
    property string micVolumetext: Pipewire.mutedSource ? "󰍭 " : "󰍬" + "  " + Pipewire.volumeSource + "% "

    implicitWidth: content.implicitWidth + 24

    StyledMouseArea {
        id: timeHover
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent

        onContainsMouseChanged: {
            States.dockElementHovered = containsMouse;
        }
    }

    Row {
        id: content

        spacing: 10
        anchors.centerIn: parent

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: "󱅫"
            font.pixelSize: Config.style.font.size.icon
            color: Colors.md3.secondary
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            spacing: 0

            StyledText {
                text: "No notifications"
                font.pixelSize: Config.style.font.size.small
                font.bold: true
                color: Colors.md3.secondary
            }

            StyledText {
                text: root.batteryText + " " + root.volumetext + " " + root.micVolumetext
                font.pixelSize: Config.style.font.size.small
                opacity: 0.7
            }
        }
    }
}
