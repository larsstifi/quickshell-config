import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services

Item {
  id: root
  property var padding: 15
  implicitWidth: 350
  implicitHeight: 350

  ColumnLayout {
    visible: Media.player !== null
    Layout.preferredWidth: root.contentWidth
    Layout.preferredHeight: root.contentHeight
    anchors.fill: parent
    anchors.margins: root.padding
    spacing: 4
    Label {
      id: trackNameLabel
      bold: true
      Layout.fillWidth: true
      text: Media.player?.trackTitle ?? ""
      elide: Text.ElideRight
      horizontalAlignment: Text.AlignHCenter
    }
    Label {
      id: trackArtitstLabel
      Layout.fillWidth: true
      text: Media.player?.trackArtist ?? ""
      elide: Text.ElideRight
      horizontalAlignment: Text.AlignHCenter
    }
    Item {
      id: artCell
      Layout.fillWidth: true
      Layout.fillHeight: true

      ClippingRectangle {
        anchors.centerIn: parent
        width: Math.min(artCell.width, artCell.height)
        height: width
        radius: Theme.boxRadius
        color: "transparent"

        Image {
          anchors.fill: parent
          source: Media.player?.trackArtUrl ?? ""
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
        }
      }
    }

    RowLayout {
      Layout.preferredWidth: root.contentWidth
      StyledSlider {
        id: scrubSlider
        property real dragValue: 0

        Layout.fillWidth: true
        value: {
          if (dragging) {
            return dragValue;
          }
          const len = Media.player?.length ?? 0;
          return len > 0 ? Media.player.position / len : 0;
        }

        onMoved: v => dragValue = v
        // follow the mouse locally
        onReleased: v => {                   // seek once, on release
          if (Media.player !== null && Media.player.canSeek && Media.player.positionSupported) {
            Media.player.position = v * Media.player.length;
          }
        }
      }
      Label {
        text: Format.time(Media.player?.position ?? 0) + " / " + Format.time(Media.player?.length ?? 0)
      }
    }
    RowLayout {
      Layout.alignment: Qt.AlignHCenter
      IconButton {
        visible: Media.player?.canGoPrevious ?? false
        icon: "\uf048"
        onClicked: Media.player.previous()
      }

      IconButton {
        visible: Media.player !== null
        icon: root.musicPlaying ? "\uf04c" : "\uf04b"
        onClicked: Media.player.togglePlaying()
      }

      IconButton {
        visible: Media.player?.canGoNext ?? false
        icon: "\uf051"
        onClicked: Media.player.next()
      }
    }
  }

  // update seek position
  FrameAnimation {
    // only emit the signal when the position is actually changing.
    running: Media.player?.isPlaying && root.visible
    // emit the positionChanged signal every frame.
    onTriggered: Media.player?.positionChanged()
  }
}
