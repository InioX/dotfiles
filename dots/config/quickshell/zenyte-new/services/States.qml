pragma Singleton
pragma ComponentBehavior: Bound
import qs.services
import qs.services.niri
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property string launcherQuery: ""
    signal launcherMove(int delta)
    signal launcherActivate

    property bool launcherHitboxHovered: false
    property bool launcherElementHovered: false
    property bool launcherPopoutOpened: false
    property bool launcherKeybindOpened: false
    property bool launcherHovered: launcherHitboxHovered || launcherElementHovered || launcherPopoutOpened || launcherKeybindOpened

    property bool dockEmptyWorkspace: Config.dock.visible.empty_workspace && root.showOnEmptyWorkspace
    property bool dockHitboxHovered: false
    property bool dockElementHovered: false
    property bool dockPopoutOpened: false
    property bool dockHovered: dockHitboxHovered || dockElementHovered || dockPopoutOpened || dockEmptyWorkspace || launcherHovered

    property bool showDimScreen: dockPopoutOpened || launcherHovered

    property bool needsExclusiveFocus: launcherHovered

    property bool barWasAlreadyShowing: false
    property bool isLauncherOpened: false
    property bool isSoundSettingsOpened: false
    property bool isSettingsOpened: false

    property string launcherTab: {
        switch (launcherTabIndex) {
        case 0:
            return "apps";
        case 1:
            return "projects";
        default:
            return "apps";
        }
    }

    property int launcherTabIndex

    function cycleTabs() {
        if (launcherTabIndex == 0) {
            return launcherTabIndex = 1;
        }

        if (launcherTabIndex == 1) {
            return launcherTabIndex = 0;
        }

        launcherTabIndex += 1;
    }

    function previousTab() {
        if (launcherTabIndex == 0)
            return;
        launcherTabIndex -= 1;
    }

    function nextTab() {
        if (launcherTabIndex == 1)
            return;
        launcherTabIndex += 1;
    }

    property bool isSpecialOpen: false

    property bool showInOverview: {
        if (!Compositors.isNiri) {
            return false;
        }

        return Niri.isOverview;
    }

    property bool showOnEmptyWorkspace: {
        if (Compositors.isNiri) {
            return !(Niri.focusedWindow);
        }

        if (Compositors.isHyprland) {
            return Hyprland.focusedWorkspace.toplevels.values.length == 0 && !root.isSpecialOpen;
        }

        return false;
    }

    property bool hasFullscreenWindow: {
        if (Compositors.isNiri) {
            return Niri.hasFullscreenToplevelOnScreen(Quickshell.screens[0]);
        }

        if (Compositors.isHyprland) {
            // TODO: Fix the warning about wayland being null
            // Have to use Hyprland.activeToplevel.wayland.fullscreen because special workspaces dont work with the first one
            return Hyprland.focusedWorkspace.hasFullscreen || Hyprland.activeToplevel?.wayland?.fullscreen;
        }

        return false;
    }

    Connections {
        target: Hyprland
        enabled: Compositors.isHyprland

        function onRawEvent(event) {
            if (event.name === "activespecial" || event.name === "activespecialv2") {
                // because it returns something like special,DP-1
                // parse it as two args[0] and args[1]
                const args = event.parse(2);

                // If the workspace name (args[0]) is NOT empty, there is a special workspace opened
                if (args && args.length > 0 && args[0] !== "") {
                    root.isSpecialOpen = true;
                } else {
                    root.isSpecialOpen = false;
                }
            }
        }
    }

    readonly property bool baseBarVisibility: (Config.bar.visible.always && !hasFullscreenWindow) || (Config.bar.visible.overview && root.showInOverview) || (Config.bar.visible.empty_workspace && root.showOnEmptyWorkspace) || Config.bar.visible.on_top
    property bool forceShowBar: root.isLauncherOpened || root.isSoundSettingsOpened
    property bool showBar: baseBarVisibility || forceShowBar

    readonly property bool baseDockVisibility: (Config.dock.visible.always && !hasFullscreenWindow) || (Config.dock.visible.overview && root.showInOverview) || (Config.dock.visible.empty_workspace && root.showOnEmptyWorkspace) || Config.dock.visible.on_top

    property bool showDock: baseDockVisibility

    property bool exclusiveFocus: root.isLauncherOpened

    property bool wasLauncherOpened: false

    signal requestLauncherToggle
    signal requestSoundSettingsToggle

    function toggleTab(tabIndex) {
        if (!root.isLauncherOpened) {
            root.isLauncherOpened = true;
            root.requestLauncherToggle();
        } else {
            if (root.launcherTabIndex == tabIndex) {
                root.requestLauncherToggle();
            }
        }

        if (root.launcherTabIndex !== tabIndex) {
            return root.launcherTabIndex = tabIndex;
        }
    }

    IpcHandler {
        target: "root"

        function toggleLauncher(): void {
            root.launcherKeybindOpened = !root.launcherKeybindOpened;
        }

        function saveConfig(): void {
            Config.saveConfig();
        }
    }
}
