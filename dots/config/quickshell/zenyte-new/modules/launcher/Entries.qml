import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: root

    property var pinnedAppIds: Config.launcher.pinned_apps
    readonly property string query: States.launcherQuery

    color: Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    function isAppPinned(appId) {
        return pinnedAppIds.indexOf(appId) !== -1;
    }

    function execute(entry) {
        if (entry)
            entry.execute();
    }

    readonly property int maxHeight: 400
    readonly property bool hasResults: list.count > 0

    property real shownHeight: hasResults ? Math.min(list.contentHeight, maxHeight) : 0

    Behavior on shownHeight {
        StyledSpringAnimation {}
    }

    implicitWidth: 500
    implicitHeight: Math.max(0, shownHeight)

    visible: implicitHeight > 0.5

    ScriptModel {
        id: filtered
        values: {
            const pinTracker = root.pinnedAppIds;
            let allEntries = [...DesktopEntries.applications.values];
            const q = root.query.trim().toLowerCase();

            if (q !== "") {
                allEntries = allEntries.filter(d => d.name && d.name.toLowerCase().includes(q));
            }

            allEntries.sort((a, b) => {
                let aPinned = root.isAppPinned(a.id);
                let bPinned = root.isAppPinned(b.id);

                if (aPinned === bPinned) {
                    return a.name.localeCompare(b.name);
                }
                return aPinned ? -1 : 1;
            });

            return allEntries;
        }
    }

    Connections {
        target: States

        function onLauncherMove(delta) {
            const next = list.currentIndex + delta;
            if (next >= 0 && next < list.count) {
                list.currentIndex = next;
                list.positionViewAtIndex(next, ListView.Contain);
            }
        }

        function onLauncherActivate() {
            root.execute(filtered.values[list.currentIndex]);
        }

        function onLauncherQueryChanged() {
            list.currentIndex = filtered.values.length > 0 ? 0 : -1;
            list.positionViewAtBeginning();
        }
    }

    ListView {
        id: list

        anchors.fill: parent

        clip: true

        spacing: 0

        model: filtered.values
        currentIndex: filtered.values.length > 0 ? 0 : -1

        delegate: Rectangle {
            id: rect

            required property var modelData
            required property int index

            readonly property bool selected: ListView.isCurrentItem
            readonly property bool isFirst: index === 0
            readonly property bool isLast: index === ListView.view.count - 1

            width: ListView.view.width - 2
            anchors.horizontalCenter: parent.horizontalCenter

            height: 50

            color: selected ? Colors.md3.surface_container_high : "transparent"

            topLeftRadius: isFirst ? Config.style.rounding.small : 0
            topRightRadius: isFirst ? Config.style.rounding.small : 0
            bottomLeftRadius: isLast ? Config.style.rounding.small : 0
            bottomRightRadius: isLast ? Config.style.rounding.small : 0

            Behavior on y {
                StyledSpringAnimation {}
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                StyledAppIcon {
                    id: icon

                    rounding: Config.style.rounding.small
                    Layout.alignment: Qt.AlignVCenter

                    focused: modelData.window?.activated ?? false
                    hovered: rect.selected

                    icon: modelData.icon
                    wantedSize: 30
                }

                Column {
                    Layout.fillWidth: true

                    StyledText {
                        text: rect.modelData.name
                        font.pixelSize: Config.style.font.size.small
                    }

                    StyledText {
                        text: rect.modelData.id
                        font.pixelSize: Config.style.font.size.small
                        color: Colors.md3.outline_variant
                    }
                }

                Rectangle {
                    id: pinButton

                    property bool isPinned: root.isAppPinned(rect.modelData.id)

                    color: isPinned ? Colors.md3.primary : Colors.md3.surface_container_high
                    border.color: isPinned ? Colors.md3.primary : Colors.md3.outline_variant
                    border.width: 1

                    width: 30
                    height: 30
                    radius: pinButton.width

                    StyledText {
                        id: text

                        anchors.fill: parent
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter

                        text: pinButton.isPinned ? "󰐃" : "󰤱"
                        color: pinButton.isPinned ? Colors.md3.on_primary : Colors.md3.on_surface

                        font.pixelSize: Config.style.font.size.icon_small
                    }
                }
            }
        }
    }
}
