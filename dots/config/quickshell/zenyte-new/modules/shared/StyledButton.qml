import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: button

    property string icon: ""
    property string text: "Text"

    readonly property bool hovered: buttonHover.containsMouse

    signal clicked

    color: buttonHover.pressed ? Colors.md3.surface_container_highest : hovered ? Colors.md3.surface_container_high : Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    implicitWidth: row.implicitWidth + 24
    implicitHeight: row.implicitHeight + 12

    Behavior on color {
        ColorAnimation {
            duration: 100
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            visible: button.icon !== ""
            text: button.icon
            font.pixelSize: Config.style.font.size.icon_small
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            text: button.text
            font.pixelSize: Config.style.font.size.medium
        }
    }

    StyledMouseArea {
        id: buttonHover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
