import QtQuick
import qs.services

// A value with its icon on the right. The icon carries the accent colour.
Row {
  id: root
  property string text
  property string icon
  property color color: Theme.foreground
  property color iconColor: Theme.foreground

  spacing: 4

  Label {
    text: root.text
    color: root.color
    visible: root.text !== ""
  }

  Label {
    text: root.icon
    color: root.iconColor
    visible: root.icon !== ""
  }
}
