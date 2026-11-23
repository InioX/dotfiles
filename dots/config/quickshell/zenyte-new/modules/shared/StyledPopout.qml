import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: root

    required property Item target
    property bool bottom: true
    property bool open: false
    property int gap: 20
    property int slide: 12
    property int padding: 6
    property real minWidth: 0
    property color cardColor: Colors.md3.surface

    // The single item declared inside StyledPopout { ... }
    default property Item content

    onContentChanged: {
        if (!content)
            return;
        content.parent = holder;
        content.anchors.fill = holder;
    }

    anchor.item: target
    anchor.edges: bottom ? Edges.Top : Edges.Bottom
    anchor.gravity: bottom ? Edges.Top : Edges.Bottom
    anchor.adjustment: PopupAdjustment.SlideX

    property real progress: open ? 1 : 0
    Behavior on progress {
        StyledSpringAnimation {}
    }

    visible: open || progress > 0
    color: "transparent"

    implicitWidth: card.width
    implicitHeight: card.height + gap + slide

    Rectangle {
        id: card

        width: Math.max(root.content ? root.content.implicitWidth + root.padding * 2 : 0, root.minWidth)
        height: root.content ? root.content.implicitHeight + root.padding * 2 : 0
        radius: 20
        color: root.cardColor

        anchors.top: root.bottom ? undefined : parent.top
        anchors.bottom: root.bottom ? parent.bottom : undefined
        anchors.topMargin: root.gap
        anchors.bottomMargin: root.gap

        border.width: root.cardColor.a === 0 ? 0 : 1
        border.color: Colors.md3.outline_variant

        opacity: root.progress
        scale: 0.95 + 0.05 * root.progress
        transformOrigin: root.bottom ? Item.Bottom : Item.Top
        transform: Translate {
            y: (1 - root.progress) * root.slide * (root.bottom ? 1 : -1)
        }

        // The content is reparented into this item and fills it
        Item {
            id: holder
            anchors.fill: parent
            anchors.margins: root.padding
        }
    }
}
