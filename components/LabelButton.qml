
import QtQuick

// BarButton with a single glyph or short text.
BarButton {
  id: root
  property alias text : label.text
  property alias color: label.color
  property alias bold: label.bold

  Label {
    id: label
  }
}
