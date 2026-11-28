import QtQuick
import qs.components
import qs.services

HoverReveal {
  id: root
  spacing: 4
  keepOpen: slider.dragging

  trigger: IconButton {
    icon: NightLight.active ? "\uf186" : "\uf522"     // moon : sun
    iconColor: NightLight.active ? Theme.warning : Theme.accent
    onClicked: NightLight.toggle()
  }

  StyledSlider {
    id: slider
    width: 100
    value: NightLight.warmth
    fillColor: NightLight.active ? Theme.warning : Theme.muted
    onMoved: v => NightLight.setWarmth(v)
  }

  IconButton {
    icon: NightLight.temperature + "K"
    iconColor: NightLight.active ? Theme.accennt : Theme.muted
    implicitWidth: maxWidth.width + hPadding * 2
    onClicked: NightLight.toggle()

    TextMetrics {
      id: maxWidth
      font.family: Theme.font
      font.pixelSize: 14
      text: "6500K"
    }
  }

  // explicit `data:`, so it lands on the root and not in the revealed row
  data: WheelHandler {
    onWheel: event => NightLight.setWarmth(NightLight.warmth + (event.angleDelta.y > 0 ? 0.05 : -0.05))
  }
}
