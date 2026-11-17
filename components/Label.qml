import QtQuick
import qs.services

// Plain bar text: Theme font, size 14, vertically centred.
Text {
  id: root
  property bool bold: false
  property var pixelSize: 14

  color: Theme.accent
  font.family: Theme.font
  font.pixelSize: root.pixelSize
  font.bold: root.bold
  verticalAlignment: Text.AlignVCenter
}
