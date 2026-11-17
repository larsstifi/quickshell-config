import QtQuick
import Quickshell
import qs.components
import qs.services

// Several different actions, so: several buttons inside a HoverReveal.
HoverReveal {
  id: root

  trigger: IconButton {
    icon: "\uf011"
    onClicked: Quickshell.execDetached(["shutdown", "now"])
  }

  Repeater {
    model: [
      {
        icon: "\uf021",
        cmd: ["reboot"]
      },
      {
        icon: "\uf08b",
        cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"]
      },
      {
        icon: "\uf023",
        cmd: ["sh", "-c", "hyprlock & sleep 0.5 && systemctl suspend"]
      }
    ]

    IconButton {
      required property var modelData
      icon: modelData.icon
      onClicked: Quickshell.execDetached(modelData.cmd)
    }
  }
}
