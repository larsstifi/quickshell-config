import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.widgets
import qs.services
import qs.components

PanelWindow {
  id: barWindow
  required property var modelData
  screen: modelData
  color: "transparent"
  implicitHeight: Math.max(leftSection.implicitHeight, centerSection.implicitHeight, rightSection.implicitHeight) + 8

  property var margin: 5
  margins {
    top: margin
    left: margin
    right: margin
  }

  NotifPopups {
    bar: barWindow
  }

  Rectangle {
    id: topBar
    border.color: Theme.accent
    border.width: 0
    color: Theme.backgroundLight
    anchors.fill: parent
    radius: Theme.boxRadius
    opacity: Theme.opacity
    layer.enabled: true

    // 1. LEFT SECTION - Anchored to the left
    RowLayout {
      id: leftSection
      anchors.left: parent.left
      anchors.leftMargin: 12
      anchors.verticalCenter: parent.verticalCenter
      implicitHeight: workspaces.implicitHeight
      spacing: 6
      Text {
        text: "\udb82\udcc7"
        font.pixelSize: 25
        color: Theme.background
      }

      WidgetBox {
        HyprlandWorkspaces {
          id: workspaces
          screen: barWindow.screen
        }
      }
      WidgetBox {
        AudioMenu {}
        VolumeControl {}
      }
    }

    RowLayout {
      id: centerSection
      spacing: 6
      anchors.centerIn: parent
      WidgetBox {
        Clock {
          bar: topBar
        }
      }
    }

    // 3. RIGHT SECTION - Anchored to the right
    RowLayout {
      id: rightSection
      anchors.right: parent.right
      anchors.rightMargin: 4
      anchors.verticalCenter: parent.verticalCenter
      spacing: 6

      WidgetBox {
        SystemTrayWidget {}
      }
      WidgetBox {
        CpuStatsMenu {}
        GpuStatsMenu {}
        NetworkStatsMenu {}
      }   // several widgets can share one box
      WidgetBox {
        NotifMenu {}
        NightLightControl {}
        WallpaperButton {}
        IdleButton {}
        PowerMenu {}
      }
    }
  }
}
