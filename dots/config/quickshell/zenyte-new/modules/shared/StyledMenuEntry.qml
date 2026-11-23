import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts

Rectangle {
    id: entry

    property string icon: ""
    property string text: ""

    readonly property bool hovered: mouse.containsMouse
    signal clicked

    Layout.fillWidth: true
    implicitWidth: row.implicitWidth + 24
    implicitHeight: 40

    radius: Config.style.rounding.small

    color: mouse.pressed ? Colors.md3.surface_container_highest : hovered ? Colors.md3.surface_container_high : Colors.md3.surface_container

    border.width: 1
    border.color: Colors.md3.outline_variant

    Behavior on color {
        ColorAnimation {
            duration: 100
        }
    }

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 20

        StyledText {
            visible: entry.icon !== ""
            text: entry.icon
            font.pixelSize: Config.style.font.size.icon_medium
            color: Colors.md3.on_surface
        }

        StyledText {
            Layout.fillWidth: true
            text: entry.text
            font.pixelSize: Config.style.font.size.small
            color: Colors.md3.on_surface
        }
    }

    StyledMouseArea {
        id: mouse
        anchors.fill: parent
        onClicked: entry.clicked()
    }
}
