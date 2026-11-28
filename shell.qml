//@ pragma UseQApplication
import Quickshell
import QtQuick
import qs.layouts
import qs.components
import qs.widgets

Scope {
  id: root

  Shortcuts{}

  Variants {
    model: Quickshell.screens
    Bar {
      anchors {
        top: true
        left: true
        right: true
      }
    }
  }
}
