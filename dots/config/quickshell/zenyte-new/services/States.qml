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
    signal launcherComplete
    signal launcherSetText(string text)
    signal launcherTogglePin

    property bool launcherHitboxHovered: false
    property bool launcherElementHovered: false
    property bool launcherPopoutOpened: false
    property bool launcherKeybindOpened: false
    property bool launcherOpened: launcherHitboxHovered || launcherElementHovered || launcherPopoutOpened || launcherKeybindOpened

    property bool dockEmptyWorkspace: Config.dock.visible.empty_workspace && root.showOnEmptyWorkspace
    property bool dockHitboxHovered: false
    property bool dockElementHovered: false
    property bool dockPopoutOpened: false
    property bool dockMenuOpened: false
    property bool dockOpened: dockHitboxHovered || dockElementHovered || dockPopoutOpened || dockEmptyWorkspace || launcherOpened || dockMenuOpened

    property bool showDimScreen: launcherOpened

    property bool needsExclusiveFocus: launcherOpened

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
