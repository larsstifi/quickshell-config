// widgets/NotifPopup.qml
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.services
import qs.components

Scope {
  id: root
  required property var bar
  property list<Notification> shown: []

  function hide(n) {
    root.shown = root.shown.filter(p => p !== n);
  }

  Connections {
    target: Notifs
    function onReceived(n) {
      if (!Notifs.dnd) {
        root.shown = [...root.shown, n];
        n.closed.connect(() => root.hide(n));
      }
    }
  }

  LazyLoader {
    active: root.shown.length > 0

    PopupWindow {
      anchor.window: root.bar
      anchor.rect.x: root.bar.width - implicitWidth - root.bar.margin
      anchor.rect.y: root.bar.height + root.bar.margin
      visible: true
      color: "transparent"
      implicitWidth: col.implicitWidth
      implicitHeight: col.implicitHeight

      Column {
        id: col
        spacing: 6

        Repeater {
          model: root.shown
          delegate: NotifCard {
            id: card
            required property Notification modelData
            n: modelData
            onCloseClicked: Notifs.dismiss(modelData)

            Timer {
              running: true
              interval: 5000
              onTriggered: root.hide(card.n)
            }
          }
        }
      }
    }
  }
}
