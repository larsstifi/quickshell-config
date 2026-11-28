pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland

Singleton {
  id: root
  property bool dnd: false

  readonly property var list: server.trackedNotifications.values
  readonly property int count: list.length

  signal received(var notification)

  NotificationServer {
    id: server
    keepOnReload: true
    bodySupported: true
    bodyMarkupSupported: true
    actionsSupported: true
    imageSupported: true
    persistenceSupported: true

    onNotification: n => {
      n.tracked = true;
      root.received(n);
    }
  }

  function dismiss(n) {
    n.dismiss();
  }

  function clearAll() {
    for (const n of [...list]) {
      n.dismiss();
    }
  }
  function focusSender(n) {
    const def = n.actions.find(a => a.identifier === "default");
    if (def) {
      def.invoke();
      return;
    }
    const id = (n.desktopEntry || n.appName).toLowerCase();
    const win = ToplevelManager.toplevels.values.find(t => t.appId.toLowerCase() === id);
    if (win) {
      win.activate();
    }
  }
}
