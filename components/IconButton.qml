import QtQuick

// BarButton with a single glyph or short text.
BarButton {
  id: root
  property alias icon: label.text
  property alias iconColor: label.color
  property alias bold: label.bold

  Label {
    id: label
  }
}
