import "services"
import "modules/shared"
import "modules/dock"

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    Dock {}

    IpcHandler {
        target: "root"

        function toggleLauncher(): void {
            root.showLauncher = !root.showLauncher;
        }

        function saveConfig(): void {
            Config.saveConfig();
        }
    }
}
