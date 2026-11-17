import QtQuick
import Quickshell
import qs.components
import qs.services

// One action (open htop), so: one BarButton holding a HoverReveal of labels.
BarButton {
  id: root
  onClicked: Quickshell.execDetached(["alacritty", "-e", "htop"])

  HoverReveal {
    keepOpen: root.hovered
    spacing: 10

    trigger: IconLabel {
      text: Format.pct(SysStats.cpu)
      icon: "\uf2db"
      color: SysStats.cpu > 0.85 ? Theme.error : Theme.foreground
      iconColor: SysStats.cpu > 0.85 ? Theme.error : Theme.accent
    }

    IconLabel {
      text: Format.deg(SysStats.cpuTemp)
      icon: "\uf2c9"
      color: SysStats.cpuTemp > 80 ? Theme.error : Theme.foreground
      iconColor: SysStats.cpuTemp > 80 ? Theme.error : Theme.accent
    }

    IconLabel {
      text: Format.pct(SysStats.ram)
      icon: "\u{F035B}"
      color: SysStats.ram > 0.85 ? Theme.error : Theme.foreground
      iconColor: SysStats.ram > 0.85 ? Theme.error : Theme.accent
    }
  }
}
