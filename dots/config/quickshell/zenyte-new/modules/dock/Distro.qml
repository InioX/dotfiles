import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell

Rectangle {
    color: timeHover.containsMouse ? Colors.md3.surface_container_high : Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    implicitWidth: text.width + 24

    StyledMouseArea {
        id: timeHover
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent

        onContainsMouseChanged: {
            States.dockElementHovered = containsMouse;
        }

        onClicked: {
            States.launcherKeybindOpened = !States.launcherKeybindOpened;
        }
    }

    StyledText {
        id: text

        anchors.centerIn: parent

        text: "󰀻"
        font.pixelSize: Config.style.font.size.icon
        color: Colors.md3.secondary
    }
}
