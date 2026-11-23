import "services"
import "modules/shared"
import "modules/dock"
import "modules/dim"

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    Dim {}

    Dock {}
}
