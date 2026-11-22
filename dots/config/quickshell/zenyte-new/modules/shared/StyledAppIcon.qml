import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import Quickshell
import qs.services

Rectangle {
    id: root
    required property string icon
    property int rounding: 30
    property int wantedSize: 40

    property color backgroundColor: root.hovered ? Colors.md3.secondary_container : Colors.md3.primary_container
    property color iconColor: root.hovered ? Colors.md3.on_secondary_container : Colors.md3.on_primary_container
    property bool focused: false
    property bool hovered: false
    property int borderSize: 2

    implicitWidth: imageIcon.width + 10
    implicitHeight: imageIcon.height + 6
    color: root.backgroundColor
    radius: root.rounding

    border.width: root.focused ? root.borderSize : 0
    border.color: Colors.md3.primary

    Behavior on wantedSize {
        StyledSpringAnimation {}
    }

    Behavior on border.width {
        StyledSpringAnimation {}
    }

    IconImage {
        id: imageIcon

        anchors.centerIn: parent
        source: Quickshell.iconPath(root.icon, "image-missing")
        implicitSize: root.wantedSize

        layer.enabled: true
        layer.smooth: true

        layer.effect: MultiEffect {
            colorization: 1.0
            colorizationColor: root.iconColor
        }
    }
}
