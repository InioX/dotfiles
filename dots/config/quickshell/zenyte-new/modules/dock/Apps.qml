import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

RowLayout {
    id: rowLayout
    spacing: 16

    Repeater {
        model: DockApps.items

        delegate: ColumnLayout {
            id: delegateRoot
            required property var modelData
            required property int index

            Layout.alignment: Qt.AlignVCenter
            spacing: 8

            MouseArea {
                id: dockIconMouseArea

                Layout.preferredWidth: Config.dock.icons.size
                Layout.preferredHeight: Config.dock.icons.size
                Layout.alignment: Qt.AlignHCenter

                HoverHandler {
                    id: iconHover
                    cursorShape: Qt.PointingHandCursor
                    blocking: false

                    onHoveredChanged: {
                        States.dockElementHovered = hovered;
                    }
                }

                StyledAppIcon {
                    id: icon

                    property int normalSize: Config.dock.icons.size - 2
                    property int hoverSize: Config.dock.icons.size
                    property int pressSize: Config.dock.icons.size - 4

                    property int actualSize: dockIconMouseArea.pressed ? pressSize : iconHover.hovered ? hoverSize : normalSize

                    anchors.centerIn: parent

                    rounding: Config.style.rounding.small

                    focused: modelData.window?.activated ?? false
                    // hovered: iconHover.hovered

                    icon: modelData.icon
                    wantedSize: actualSize
                }

                onClicked: {
                    if (modelData.isRunning && modelData.window) {
                        modelData.window.activate();
                    } else {
                        Quickshell.execDetached(["sh", "-c", "setsid -f " + modelData.command]);
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 6
                Layout.preferredHeight: 5
                radius: 2
                color: modelData.isRunning ? Colors.md3.primary : "transparent"
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }
}
