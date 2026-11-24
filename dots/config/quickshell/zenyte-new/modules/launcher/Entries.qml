import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

ClippingRectangle {
    id: root

    readonly property var commands: [
        {
            name: "save-config",
            icon: "󰆓",
            desc: "Save the configuration file",
            run: () => Config.saveConfig()
        },
        {
            name: "wallpaper",
            icon: "󰸉",
            desc: "Pick a wallpaper",
            items: filter => root.wallpaperItems(filter)
        },
        {
            name: "windows",
            icon: "",
            desc: "Reboot into Windows",
            run: () => Quickshell.execDetached(["systemctl", "reboot", "--boot-loader-entry=auto-windows"])
        },
        {
            name: "restart",
            icon: "󰜉",
            desc: "Restart",
            run: () => Quickshell.execDetached(["reboot"])
        },
        {
            name: "shutdown",
            icon: "󰐥",
            desc: "Shut down",
            run: () => Quickshell.execDetached(["shutdown", "now"])
        },
    ]

    readonly property string wallpaperDir: Quickshell.env("HOME") + "/pics/walls/"

    readonly property string thumbDir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/quickshell/wallpaper-thumbs"

    property var wallpaperFiles: []
    property var pendingFiles: []
    property bool inWallpaperMode: false

    function scanWallpapers() {
        if (scanner.running)
            return;

        pendingFiles = [];
        scanner.progressive = wallpaperFiles.length === 0;
        scanner.running = true;
    }

    Component.onCompleted: scanWallpapers()

    Process {
        id: scanner

        property bool progressive: false

        command: ["bash", Quickshell.shellPath("scripts/wallpaper-scan.sh"), root.wallpaperDir, root.thumbDir]

        stdout: SplitParser {
            onRead: line => {
                const tab = line.indexOf("\t");
                if (tab < 0)
                    return;

                const path = line.slice(tab + 1);

                root.pendingFiles.push({
                    hash: line.slice(0, tab),
                    path: path,
                    rel: path.slice(root.wallpaperDir.length).replace(/^\/+/, "")
                });

                if (scanner.progressive && root.pendingFiles.length % 20 === 0)
                    root.wallpaperFiles = root.pendingFiles.slice();
            }
        }

        onExited: root.wallpaperFiles = root.pendingFiles.slice()
    }

    property var pinnedAppIds: Config.launcher.pinned_apps
    readonly property string query: States.launcherQuery

    readonly property int maxHeight: 400
    readonly property bool hasResults: list.count > 0

    color: Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    property real shownHeight: hasResults ? Math.min(list.contentHeight + root.border.width * 2, maxHeight) : 0

    Behavior on shownHeight {
        StyledSpringAnimation {}
    }

    implicitWidth: 500
    implicitHeight: Math.max(0, shownHeight)

    visible: implicitHeight > 0.5

    function isAppPinned(appId) {
        return pinnedAppIds.indexOf(appId) !== -1;
    }

    function togglePin(appId) {
        const pins = Config.launcher.pinned_apps;
        Config.launcher.pinned_apps = pins.includes(appId) ? pins.filter(id => id !== appId) : [...pins, appId];
        Config.saveConfig();
    }

    function parse(raw) {
        const body = raw.replace(/^\s+/, "").slice(1);
        const sp = body.search(/\s/);
        const name = (sp === -1 ? body : body.slice(0, sp)).toLowerCase();
        const rest = sp === -1 ? "" : body.slice(sp + 1);

        const args = [];
        const re = /"([^"]*)(?:"|$)|'([^']*)(?:'|$)|(\S+)/g;
        let m;
        while ((m = re.exec(rest)) !== null)
            args.push(m[1] !== undefined ? m[1] : m[2] !== undefined ? m[2] : m[3]);

        return {
            name: name,
            spaced: sp !== -1,
            rest: rest.trim(),
            args: args
        };
    }

    function wallpaperItems(filter) {
        const q = filter.toLowerCase();
        const out = [];

        for (const f of wallpaperFiles) {
            if (q !== "" && !f.rel.toLowerCase().includes(q))
                continue;

            const file = f.rel.split("/").pop();

            out.push({
                kind: "wallpaper",
                id: f.path,
                name: file.replace(/\.[^.]+$/, ""),
                sub: f.rel,
                thumb: "file://" + encodeURI(root.thumbDir + "/" + f.hash + ".jpg"),
                apply: () => Quickshell.execDetached(["matugen", "image", f.path, "--type", "scheme-smart", "--mode", "dark", "--prefer", "saturation"])
            });
        }
        return out;
    }

    function commandItems(raw) {
        const p = parse(raw);

        if (p.spaced) {
            const c = commands.find(c => c.name === p.name);
            if (c && c.items)
                return c.items(p.rest);
        }

        const out = [];
        for (const c of commands) {
            let s = 0;
            if (p.spaced)
                s = c.name === p.name ? 100 : 0;
            else if (p.name === "")
                s = 1;
            else if (c.name === p.name)
                s = 100;
            else if (c.name.startsWith(p.name))
                s = 80;
            else if (c.name.includes(p.name))
                s = 40;

            if (s === 0)
                continue;

            out.push({
                kind: "command",
                id: c.name,
                name: "/" + c.name,
                sub: c.desc + (c.usage ? "  ·  /" + c.name + " " + c.usage : ""),
                icon: c.icon,
                cmd: c,
                score: s
            });
        }

        out.sort((a, b) => b.score - a.score || a.name.localeCompare(b.name));
        return out;
    }

    function activate(item) {
        if (!item)
            return;

        if (item.kind === "command") {
            const p = parse(root.query);

            if (item.cmd.items || (item.cmd.needsArgs && p.args.length === 0)) {
                States.launcherSetText("/" + item.id + " ");
                return;
            }

            item.cmd.run(p.args);
        } else if (item.kind === "wallpaper") {
            item.apply();
        } else {
            item.entry.execute();
        }

        States.launcherKeybindOpened = false;
    }

    ScriptModel {
        id: filtered
        objectProp: "id"

        values: {
            const pinTracker = root.pinnedAppIds;
            const raw = root.query.replace(/^\s+/, "");

            if (raw.startsWith("/"))
                return root.commandItems(raw);

            const q = raw.trim().toLowerCase();

            // if (q === "") return [];

            let entries = [...DesktopEntries.applications.values].filter(d => d.name);

            if (q !== "")
                entries = entries.filter(d => d.name.toLowerCase().includes(q));

            const items = entries.map(d => ({
                        kind: "app",
                        id: d.id,
                        name: d.name,
                        sub: d.id,
                        icon: d.icon,
                        entry: d
                    }));

            items.sort((a, b) => {
                const aPinned = root.isAppPinned(a.id);
                const bPinned = root.isAppPinned(b.id);

                if (aPinned === bPinned)
                    return a.name.localeCompare(b.name);
                return aPinned ? -1 : 1;
            });

            return items;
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
            root.activate(filtered.values[list.currentIndex]);
        }

        function onLauncherComplete() {
            const item = filtered.values[list.currentIndex];

            if (item && item.kind === "command" && !root.parse(root.query).spaced)
                States.launcherSetText("/" + item.id + " ");
            else
                States.launcherMove(1);
        }

        function onLauncherQueryChanged() {
            list.currentIndex = filtered.values.length > 0 ? 0 : -1;
            list.positionViewAtBeginning();

            const raw = root.query.replace(/^\s+/, "");
            const p = raw.startsWith("/") ? root.parse(raw) : null;
            const nowIn = p !== null && p.spaced && p.name === "wallpaper";

            if (nowIn && !root.inWallpaperMode)
                root.scanWallpapers();
            root.inWallpaperMode = nowIn;
        }

        function onLauncherTogglePin() {
            const item = filtered.values[list.currentIndex];

            if (!item || item.kind !== "app")
                return;

            root.togglePin(item.id);

            Qt.callLater(() => {
                const i = filtered.values.findIndex(v => v.id === item.id);
                if (i >= 0) {
                    list.currentIndex = i;
                    list.positionViewAtIndex(i, ListView.Contain);
                }
            });
        }
    }

    ListView {
        id: list

        anchors.fill: parent
        anchors.margins: root.border.width

        clip: true
        spacing: 0

        model: filtered.values
        currentIndex: filtered.values.length > 0 ? 0 : -1

        delegate: Rectangle {
            id: rect

            required property var modelData
            required property int index

            readonly property bool selected: ListView.isCurrentItem

            width: ListView.view.width

            height: modelData.kind === "wallpaper" ? 72 : 50

            color: selected ? Colors.md3.surface_container_high : "transparent"

            Behavior on y {
                enabled: rect.modelData.kind !== "wallpaper"
                StyledSpringAnimation {}
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onPositionChanged: list.currentIndex = rect.index
                onClicked: root.activate(rect.modelData)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                StyledAppIcon {
                    visible: rect.modelData.kind === "app"

                    rounding: Config.style.rounding.small
                    Layout.alignment: Qt.AlignVCenter

                    hovered: rect.selected
                    icon: rect.modelData.kind === "app" ? rect.modelData.icon : ""
                    wantedSize: 30
                }

                Item {
                    visible: rect.modelData.kind === "command"

                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30

                    StyledText {
                        anchors.centerIn: parent
                        text: rect.modelData.icon ?? ""
                        color: Colors.md3.secondary
                        font.pixelSize: Config.style.font.size.icon
                    }
                }

                ClippingRectangle {
                    visible: rect.modelData.kind === "wallpaper"

                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 96
                    Layout.preferredHeight: 54

                    radius: Config.style.rounding.small
                    color: Colors.md3.surface_container_high

                    Image {
                        anchors.fill: parent

                        source: rect.modelData.kind === "wallpaper" ? rect.modelData.thumb : ""

                        sourceSize.width: 384
                        sourceSize.height: 216
                        asynchronous: true

                        opacity: status === Image.Ready ? 1 : 0
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 120
                            }
                        }

                        onStatusChanged: if (status === Image.Error)
                            console.warn("thumbnail failed:", source)
                    }
                }

                Column {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter

                    StyledText {
                        width: parent.width
                        text: rect.modelData.name
                        elide: Text.ElideRight
                        font.pixelSize: Config.style.font.size.small
                    }

                    StyledText {
                        width: parent.width
                        text: rect.modelData.sub
                        elide: Text.ElideRight
                        font.pixelSize: Config.style.font.size.small
                        color: Colors.md3.outline_variant
                    }
                }

                Rectangle {
                    id: pinButton

                    visible: rect.modelData.kind === "app"
                    property bool isPinned: root.isAppPinned(rect.modelData.id)

                    color: isPinned ? Colors.md3.primary : Colors.md3.surface_container_high
                    border.color: isPinned ? Colors.md3.primary : Colors.md3.outline_variant
                    border.width: 1

                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30
                    radius: width

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.togglePin(rect.modelData.id)
                    }

                    StyledText {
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
