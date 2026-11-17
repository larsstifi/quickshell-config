import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.services

RowLayout {
  id: workspaces
  required property var screen
  spacing: 6

  readonly property var currentMonitor: Hyprland.monitorFor(screen)

  Repeater {
    model: Hyprland.workspaces.values.filter(w => w.monitor === workspaces.currentMonitor)

    delegate: IconButton {
      required property var modelData
      icon: modelData.name
      bold: modelData.active
      baseColor: {
        if (modelData.urgent) {
          return Theme.error;
        }
        if (modelData.active) {
          return Theme.active;
        }
        return Theme.background;
      }
      onClicked: modelData.activate()
    }
  }
}
