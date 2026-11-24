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

        readonly property int padding: 12
        readonly property int sideMargin: Config.bar.margin.sides
        readonly property int innerMargin: 10

        readonly property real targetWidth: Config.bar.full_width ? width - sideMargin * 2 : Math.min(content.implicitWidth + padding * 2, width - sideMargin * 2)

        property bool open: false

        Connections {
            target: States

            function onDockOpenedChanged() {
                if (States.dockOpened) {
                    hideTimer.stop();
                    win.open = true;
                } else {
                    hideTimer.restart();
                }
            }
        }

        anchors {
            left: true
            right: true
            top: !Config.bar.bottom
            bottom: Config.bar.bottom
        }

        implicitHeight: Config.bar.height + Config.bar.margin.top_bottom

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay

        mask: Region {
            item: hitbox
        }

        Timer {
            id: hideTimer
            interval: 300
            onTriggered: win.open = false
        }

        Item {
            id: hitbox

            anchors {
                horizontalCenter: parent.horizontalCenter
                top: !Config.bar.bottom ? parent.top : undefined
                bottom: Config.bar.bottom ? parent.bottom : undefined
            }

            width: win.targetWidth
            height: win.open ? Config.bar.height + Config.bar.margin.top_bottom : (States.hasFullscreenWindow ? 0 : Config.bar.trigger_size)

            HoverHandler {
                onHoveredChanged: States.dockHitboxHovered = hovered
            }
        }

        Rectangle {
            id: bar

            width: win.targetWidth
            height: Config.bar.height
            color: Colors.md3.surface
            border.color: Colors.md3.outline_variant
            border.width: 1
            radius: 20

            Behavior on width {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            property int edgeMargin: win.open ? Config.bar.margin.top_bottom : -height
            Behavior on edgeMargin {
                StyledSpringAnimation {}
            }

            anchors {
                horizontalCenter: parent.horizontalCenter
                top: !Config.bar.bottom ? parent.top : undefined
                bottom: Config.bar.bottom ? parent.bottom : undefined
                topMargin: !Config.bar.bottom ? bar.edgeMargin : 0
                bottomMargin: Config.bar.bottom ? bar.edgeMargin : 0
            }

            RowLayout {
                id: content

                anchors.centerIn: parent
                width: Config.bar.full_width ? bar.width - win.padding * 2 : implicitWidth
                spacing: 10

                Distro {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Config.dock.icons.size + 6
                    Layout.bottomMargin: 13
                }

                Separator {
                    visible: !Config.bar.full_width

                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Config.dock.icons.size + 6
                    Layout.bottomMargin: 13
                }

                Apps {
                    Layout.alignment: Qt.AlignVCenter
                }

                Separator {
                    visible: !Config.bar.full_width

                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Config.dock.icons.size + 6
                    Layout.bottomMargin: 13
                }

                Time {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Config.dock.icons.size + 6
                    Layout.bottomMargin: 13
                }

                QuickSettings {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Config.dock.icons.size + 6
                    Layout.bottomMargin: 13
                }

                Tray {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Config.dock.icons.size + 6
                    Layout.bottomMargin: 13
                }

                Power {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: Config.dock.icons.size + 6
                    Layout.bottomMargin: 13
                }
            }
        }
    }
}
