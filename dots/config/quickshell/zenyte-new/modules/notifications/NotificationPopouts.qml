import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

Scope {
    PanelWindow {
        id: win

        screen: Quickshell.screens[0]

        anchors {
            top: true
            right: true
        }

        implicitWidth: 380
        implicitHeight: column.implicitHeight + 24

        visible: column.children.length > 0 && !Notifications.dnd
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "notifications"

        mask: Region {
            item: column
        }

        ColumnLayout {
            id: column
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 12
            width: 356
            spacing: 0

            Repeater {
                model: ScriptModel {
                    values: Notifs.popups
                }

                delegate: NotificationCard {
                    required property var modelData
                    entry: modelData
                    Layout.fillWidth: true
                }
            }
        }
    }
}
