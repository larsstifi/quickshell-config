//@ pragma UseQApplication
import Quickshell
import QtQuick
import qs.layouts

Scope {
  id: root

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
