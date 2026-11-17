import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.components

Item {
  id: root
  implicitWidth: btn.implicitWidth
  implicitHeight: btn.implicitHeight

  IdleInhibitor {
    id: inhibitor
    window: QsWindow.window
    enabled: Idle.inhibited
  }

  IconButton {
    id: btn
    icon: inhibitor.enabled ? "\uf06e" : "\uf070"
    onClicked: Idle.inhibited = !Idle.inhibited
  }
}
