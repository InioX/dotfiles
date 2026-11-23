import qs.services
import qs.modules.shared
import qs.modules.launcher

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

        WlrLayershell.keyboardFocus: States.needsExclusiveFocus ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        readonly property int padding: 12
        readonly property int sideMargin: Config.bar.margin.sides
        readonly property int innerMargin: 10

        readonly property real targetWidth: Config.bar.full_width ? width - sideMargin * 2 : Math.min(content.implicitWidth + padding * 2, width - sideMargin * 2)

        property bool open: false

        Region {
            id: openRegion
            item: bar
        }
        Region {
            id: emptyRegion
        }

        mask: win.open ? openRegion : emptyRegion

        Connections {
            target: States

            function onLauncherOpenedChanged() {
                if (States.launcherOpened) {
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
            top: Config.bar.bottom
            bottom: !Config.bar.bottom
        }

        implicitHeight: 700

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay

        // mask: Region {
        //     item: hitbox
        // }

        Timer {
            id: hideTimer
            interval: 300
            onTriggered: win.open = false
        }

        // Item {
        //     id: hitbox
        //
        //     anchors {
        //         horizontalCenter: parent.horizontalCenter
        //         top: Config.bar.bottom ? parent.top : undefined
        //         bottom: !Config.bar.bottom ? parent.bottom : undefined
        //     }
        //
        //     width: win.targetWidth
        //     height: win.open ? Config.bar.height + Config.bar.margin.top_bottom : Config.bar.trigger_size
        //
        //     HoverHandler {
        //         onHoveredChanged: States.launcherHitboxHovered = hovered
        //     }
        // }

        Rectangle {
            id: bar

            width: win.targetWidth
            height: content.height + win.padding
            color: "transparent"
            border.color: Colors.md3.outline_variant
            border.width: 0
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
                top: Config.bar.bottom ? parent.top : undefined
                bottom: !Config.bar.bottom ? parent.bottom : undefined
                topMargin: Config.bar.bottom ? bar.edgeMargin : 0
                bottomMargin: !Config.bar.bottom ? bar.edgeMargin : 0
            }

            ColumnLayout {
                id: content

                anchors.centerIn: parent

                width: Config.bar.full_width ? bar.width - win.padding * 2 : implicitWidth
                spacing: 10

                RowLayout {
                    spacing: 10

                    Search {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredHeight: Config.dock.icons.size + 6
                    }

                    VoiceButton {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredHeight: Config.dock.icons.size + 6
                    }
                }

                Entries {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }
    }
}
