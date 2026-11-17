import QtQuick
import Quickshell
import qs.components
import qs.services

BarButton {
  id: root
  visible: SysStats.hasGpu
  onClicked: Quickshell.execDetached(["alacritty", "-e", "htop"])

  HoverReveal {
    keepOpen: root.hovered
    spacing: 10

    trigger: IconLabel {
      text: Format.pct(SysStats.gpu)
      icon: "\u{F08AE}"
      color: SysStats.gpu > 0.85 ? Theme.error : Theme.foreground
      iconColor: SysStats.gpu > 0.85 ? Theme.error : Theme.accent
    }

    IconLabel {
      text: Format.deg(SysStats.gpuTemp)
      icon: "\uf2c9"
      color: SysStats.gpuTemp > 80 ? Theme.error : Theme.foreground
      iconColor: SysStats.gpuTemp > 80 ? Theme.error : Theme.accent
    }

    IconLabel {
      text: Format.pct(SysStats.vram)
      icon: "\u{F061A}"
      color: SysStats.vram > 0.85 ? Theme.error : Theme.foreground
      iconColor: SysStats.vram > 0.85 ? Theme.error : Theme.accent
    }
  }
}
