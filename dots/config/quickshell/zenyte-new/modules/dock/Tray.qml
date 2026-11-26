import qs.services
import qs.modules.shared

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Rectangle {
    id: root

    color: Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    implicitWidth: row.implicitWidth + 24
    visible: SystemTray.items.values.length > 0

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10

        Repeater {
            model: SystemTray.items

            delegate: MouseArea {
                id: item

                required property SystemTrayItem modelData

                width: 22
                height: 22
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor

                onContainsMouseChanged: States.dockElementHovered = containsMouse

                onClicked: mouse => {
                    const t = item.modelData;

                    if (mouse.button === Qt.MiddleButton)
                        t.secondaryActivate();
                    else if (mouse.button === Qt.RightButton || t.onlyMenu) {
                        if (t.hasMenu)
                            menuAnchor.open();
                    } else
                        t.activate();
                }

                QsMenuAnchor {
                    id: menuAnchor

                    menu: item.modelData.menu

                    anchor.item: item
                    anchor.edges: Config.bar.bottom ? Edges.Top : Edges.Bottom
                    anchor.gravity: Config.bar.bottom ? Edges.Top : Edges.Bottom

                    onVisibleChanged: States.dockMenuOpened = visible
                }

                IconImage {
                    anchors.fill: parent
                    source: item.modelData.icon
                }
            }
        }
    }
}
