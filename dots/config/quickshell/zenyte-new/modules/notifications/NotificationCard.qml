import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications

Item {
    id: root

    required property var entry

    property bool shown: false
    readonly property bool closing: entry.closing

    implicitHeight: shown && !closing ? card.implicitHeight + 8 : 0
    clip: true

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Component.onCompleted: shown = true

    Timer {
        running: root.closing
        interval: 250
        onTriggered: Notifs.remove(root.entry)
    }

    Rectangle {
        id: card

        width: parent.width
        height: implicitHeight
        implicitHeight: content.implicitHeight + 24

        color: Colors.md3.surface
        border.width: 1
        border.color: Colors.md3.outline_variant
        radius: 20

        opacity: root.shown && !root.closing ? 1 : 0
        x: root.shown && !root.closing ? 0 : 40

        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }
        Behavior on x {
            StyledSpringAnimation {}
        }

        Timer {
            interval: (root.entry.expireTimeout > 0 ? root.entry.expireTimeout : 5) * 1000
            running: !hover.hovered && !root.closing && root.entry.urgency !== NotificationUrgency.Critical
            onTriggered: root.entry.notif?.expire()
        }

        HoverHandler {
            id: hover
        }

        TapHandler {
            onTapped: {
                if (!root.closing)
                    root.entry.notif?.dismiss();
            }
        }

        RowLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            Image {
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                Layout.alignment: Qt.AlignTop
                fillMode: Image.PreserveAspectCrop
                source: root.entry.image !== "" ? root.entry.image : Quickshell.iconPath(root.entry.appIcon, "image-missing")
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                StyledText {
                    Layout.fillWidth: true
                    text: root.entry.summary
                    elide: Text.ElideRight
                    color: Colors.md3.secondary
                    font.pixelSize: Config.style.font.size.small
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.entry.body
                    wrapMode: Text.Wrap
                    maximumLineCount: 4
                    elide: Text.ElideRight
                    opacity: 0.7
                    font.pixelSize: Config.style.font.size.small
                }

                RowLayout {
                    visible: root.entry.actions.length > 0
                    spacing: 6

                    Repeater {
                        model: root.entry.actions

                        delegate: Rectangle {
                            required property var modelData
                            radius: Config.style.rounding.small
                            color: Colors.md3.surface_container_high
                            implicitWidth: label.implicitWidth + 20
                            implicitHeight: 28

                            StyledText {
                                id: label
                                anchors.centerIn: parent
                                text: modelData.text
                                font.pixelSize: Config.style.font.size.small
                            }

                            TapHandler {
                                onTapped: modelData.action.invoke()
                            }
                        }
                    }
                }
            }
        }
    }
}
