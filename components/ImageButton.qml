import QtQuick
import Quickshell.Widgets

// BarButton with an icon image (tray items, app icons).
BarButton {
  id: root
  property alias source: img.source
  property int size: 16

  IconImage {
    id: img
    implicitSize: root.size
  }
}
