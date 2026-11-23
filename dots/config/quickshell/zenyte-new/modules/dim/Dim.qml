import qs.services
import qs.modules.shared
import qs.modules.dock

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            left: true
            right: true
            top: true
            bottom: true
        }

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: "transparent"

        mask: States.showDimScreen ? null : emptyRegion
        Region {
            id: emptyRegion
        }

        Rectangle {
            id: rect

            anchors.fill: parent

            opacity: States.showDimScreen ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: States.showDimScreen ? 800 : 200
                    easing.type: States.showDimScreen ? Easing.OutCubic : Easing.InOutQuad
                }
            }

            color: Qt.rgba(0, 0, 0, 0.8)
        }
    }
}
