import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell

Rectangle {
    id: voiceButton

    color: voiceHover.containsMouse ? Colors.md3.surface_container_high : Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    implicitWidth: text.width + 28

    StyledMouseArea {
        id: voiceHover
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent

        onContainsMouseChanged: {
            States.launcherElementHovered = containsMouse;
        }

        onClicked: {}
    }

    StyledText {
        id: text

        anchors.centerIn: parent

        text: "󰍬"
        font.pixelSize: Config.style.font.size.icon_medium
        color: Colors.md3.secondary
    }
}
