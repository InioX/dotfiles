import qs.services
import qs.modules.shared

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: root

    color: hover.hovered ? Colors.md3.surface_container_high : Colors.md3.surface_container
    border.width: 1
    border.color: Colors.md3.outline_variant
    radius: Config.style.rounding.small

    implicitWidth: 500

    function submit() {
        States.launcherActivate();
        input.text = "";
        States.launcherKeybindOpened = false;
    }

    function close() {
        input.text = "";
        States.launcherKeybindOpened = false;
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.IBeamCursor
        onHoveredChanged: States.launcherElementHovered = hovered
    }

    Connections {
        target: States

        function onLauncherKeybindOpenedChanged() {
            if (States.launcherKeybindOpened) {
                Qt.callLater(() => input.forceActiveFocus());
            } else {
                input.text = "";
            }
        }

        function onLauncherSetText(text) {
            input.text = text;
            input.cursorPosition = text.length;
        }
    }

    TextField {
        id: input

        anchors.fill: parent

        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter

        font.pixelSize: Config.style.font.size.small
        color: Colors.md3.on_surface

        focus: true
        activeFocusOnPress: true

        background: Rectangle {
            color: "transparent"
        }

        onTextChanged: States.launcherQuery = text

        Keys.onDownPressed: States.launcherMove(1)
        Keys.onUpPressed: States.launcherMove(-1)
        Keys.onBacktabPressed: States.launcherMove(-1)
        Keys.onEscapePressed: States.launcherKeybindOpened = false

        Keys.onTabPressed: {
            if (States.launcherQuery.replace(/^\s+/, "").startsWith("/"))
                States.launcherComplete();
            else
                States.launcherMove(1);
        }

        Keys.onReturnPressed: event => {
            if (event.modifiers & Qt.ControlModifier)
                States.launcherTogglePin();
            else
                States.launcherActivate();
        }

        Keys.onEnterPressed: event => {
            if (event.modifiers & Qt.ControlModifier)
                States.launcherTogglePin();
            else
                States.launcherActivate();
        }

        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            text: "Type to search apps, commands, folders..."
            font: input.font
            color: Colors.md3.on_surface_variant
            elide: Text.ElideRight

            visible: input.text.length === 0 && input.preeditText.length === 0
        }
    }
}
