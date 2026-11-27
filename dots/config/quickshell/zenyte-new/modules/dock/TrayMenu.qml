import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

PopupWindow {
    id: root

    required property QsMenuHandle menu
    required property Item target

    property var stack: []
    readonly property var current: stack.length > 0 ? stack[stack.length - 1] : menu

    readonly property int pad: 6

    anchor.item: target
    anchor.edges: Config.bar.bottom ? Edges.Top : Edges.Bottom
    anchor.gravity: Config.bar.bottom ? Edges.Top : Edges.Bottom

    grabFocus: true

    implicitWidth: 240
    implicitHeight: column.implicitHeight + pad * 2
    color: "transparent"

    onVisibleChanged: {
        States.dockMenuOpened = visible;
        if (!visible)
            stack = [];
    }

    QsMenuOpener {
        id: opener
        menu: root.current
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.md3.surface
        border.width: 1
        border.color: Colors.md3.outline_variant
        radius: Config.style.rounding.small

        ColumnLayout {
            id: column

            anchors.fill: parent
            anchors.margins: root.pad
            spacing: 2

            Rectangle {
                visible: root.stack.length > 0

                Layout.fillWidth: true
                implicitHeight: 34
                radius: Config.style.rounding.small
                color: backArea.containsMouse ? Colors.md3.surface_container_high : "transparent"

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 10
                    text: "󰁍  Back"
                    color: Colors.md3.on_surface_variant
                    font.pixelSize: Config.style.font.size.small
                }

                MouseArea {
                    id: backArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.stack = root.stack.slice(0, -1)
                }
            }

            Repeater {
                model: opener.children

                delegate: Item {
                    id: row

                    required property QsMenuEntry modelData

                    readonly property bool checked: modelData.buttonType !== QsMenuButtonType.None && modelData.checkState === Qt.Checked

                    Layout.fillWidth: true
                    implicitHeight: modelData.isSeparator ? 9 : 34

                    Rectangle {
                        visible: row.modelData.isSeparator
                        anchors.centerIn: parent
                        width: parent.width - 12
                        height: 1
                        color: Colors.md3.outline_variant
                    }

                    Rectangle {
                        visible: !row.modelData.isSeparator
                        anchors.fill: parent
                        radius: Config.style.rounding.small
                        color: entryArea.containsMouse && row.modelData.enabled ? Colors.md3.surface_container_high : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8

                            StyledText {
                                visible: row.modelData.buttonType !== QsMenuButtonType.None
                                text: row.checked ? "󰄬" : ""
                                color: Colors.md3.primary
                                Layout.preferredWidth: 14
                                font.pixelSize: Config.style.font.size.small
                            }

                            IconImage {
                                visible: row.modelData.icon !== ""
                                source: row.modelData.icon
                                Layout.preferredWidth: 18
                                Layout.preferredHeight: 18
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: row.modelData.text
                                elide: Text.ElideRight
                                color: row.modelData.enabled ? Colors.md3.on_surface : Colors.md3.outline
                                font.pixelSize: Config.style.font.size.small
                            }

                            StyledText {
                                visible: row.modelData.hasChildren
                                text: "󰅂"
                                color: Colors.md3.on_surface_variant
                                font.pixelSize: Config.style.font.size.small
                            }
                        }

                        MouseArea {
                            id: entryArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: row.modelData.enabled
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                if (row.modelData.hasChildren) {
                                    root.stack = [...root.stack, row.modelData];
                                } else {
                                    row.modelData.triggered();
                                    root.visible = false;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
