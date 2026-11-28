import QtQuick
import Quickshell
import qs.components
import qs.services

HoverReveal {
  id: root
  spacing: 4
  // stay open while dragging, even if the cursor leaves the widget
  keepOpen: slider.dragging
  revealLeft: false

  trigger: IconButton {
    icon: {
      if (Audio.muted || Audio.volume === 0) {
        return "\uf026";
      }
      if (Audio.volume < 0.5) {
        return "\uf027";
      }
      return "\uf028";
    }
    iconColor: Audio.muted ? Theme.muted : Theme.accent
    onClicked: Audio.toggleMute()
  }

  StyledSlider {
    id: slider
    width: 100
    value: Audio.volume
    fillColor: Audio.muted ? Theme.muted : Theme.accent
    onMoved: v => Audio.setVolume(v)
  }

  IconButton {
    icon: Math.round(Audio.volume * 100) + "%"
    iconColor: Audio.muted ? Theme.muted : Theme.accent
    implicitWidth: maxWidth.width + hPadding * 2   // fixed: no jitter
    onClicked: Quickshell.execDetached(["pavucontrol"])

    TextMetrics {
      id: maxWidth
      font.family: Theme.font
      font.pixelSize: 14
      text: "100%"
    }
  }

  // explicit `data:`, so it lands on the root and not in the revealed row
  data: WheelHandler {
    onWheel: event => Audio.setVolume(Audio.volume + (event.angleDelta.y > 0 ? 0.05 : -0.05))
  }
}
