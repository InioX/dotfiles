pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property var popups: []
    property bool dnd: false

    function remove(entry) {
        root.popups = root.popups.filter(e => e !== entry);
        entry.destroy(500);
    }

    Component {
        id: entryComp

        QtObject {
            required property var notif
            property bool closing: false

            property string summary
            property string body
            property string image
            property string appIcon
            property int urgency
            property real expireTimeout
            property var actions: []
        }
    }

    NotificationServer {
        id: server

        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true;

            const acts = [];
            for (let i = 0; i < n.actions.length; i++)
                acts.push({
                    text: n.actions[i].text,
                    action: n.actions[i]
                });

            const entry = entryComp.createObject(root, {
                notif: n,
                summary: n.summary,
                body: n.body,
                image: n.image,
                appIcon: n.appIcon,
                urgency: n.urgency,
                expireTimeout: n.expireTimeout,
                actions: acts
            });

            n.closed.connect(() => entry.closing = true);

            root.popups = [...root.popups, entry];
        }
    }
}
