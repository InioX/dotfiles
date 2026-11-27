import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property string glyph: ""
    property string label: ""

    signal clicked

    Layout.fillWidth: true
    implicitHeight: 38
    radius: Config.style.rounding.small
    color: area.containsMouse && enabled ? Colors.md3.surface_container_high : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 10

        StyledText {
            visible: root.glyph !== ""
            text: root.glyph
            font.pixelSize: Config.style.font.size.icon_small

            Layout.preferredWidth: 20
            horizontalAlignment: Text.AlignHCenter
        }

        StyledText {
            Layout.fillWidth: true
            text: root.label
            elide: Text.ElideRight
            color: root.enabled ? Colors.md3.on_surface : Colors.md3.outline
            font.pixelSize: Config.style.font.size.small
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
