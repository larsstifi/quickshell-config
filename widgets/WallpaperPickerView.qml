import QtQuick
import Quickshell
import Qt.labs.folderlistmodel
import qs.services
import qs.components

Item {
  id: root
  signal closeRequested

  property int visibleCount: 3
  property int thumbWidth: 480
  property int thumbHeight: 270
  property int gap: 12
  property int padding: 16
  property real wheelSpeed: 1.5

  implicitWidth: visibleCount * (thumbWidth + gap) + padding * 2
  implicitHeight: thumbHeight * 1.15 + padding * 2
  focus: true

  readonly property real step: thumbWidth + gap
  // the wallpaper closest to the centre
  readonly property int centerIndex: {
    const i = Math.round((list.contentX + list.width / 2 - thumbWidth / 2) / step);
    return Math.max(0, Math.min(wallpapers.count - 1, i));
  }

  // --- start on the current wallpaper ---
  property bool positioned: false
  readonly property string current: Wallpaper.currentPath
  onCurrentChanged: tryPosition()

  Component.onCompleted: {
    forceActiveFocus();
    tryPosition();
  }

  function jumpTo(index) {
    const i = Math.max(0, Math.min(wallpapers.count - 1, index));
    list.contentX = i * step + thumbWidth / 2 - list.width / 2;   // instant, no animation
  }

  function tryPosition() {
    if (positioned || wallpapers.status !== FolderListModel.Ready || current === "") {
      return;
    }
    const index = wallpapers.indexOf("file://" + current);
    if (index >= 0) {
      positioned = true;
      Qt.callLater(jumpTo, index);   // after the ListView has laid out its items
    }
  }

  // --- actions ---
  function apply(index) {
    const path = wallpapers.get(index, "filePath");
    if (path) {
      Wallpaper.set(path);
    }
  }

  function scrollTo(x) {
    const minX = -list.leftMargin;
    const maxX = Math.max(minX, list.contentWidth + list.rightMargin - list.width);
    scrollAnim.stop();
    scrollAnim.from = list.contentX;
    scrollAnim.to = Math.max(minX, Math.min(maxX, x));
    scrollAnim.start();
  }

  function centerOn(index) {
    const i = Math.max(0, Math.min(wallpapers.count - 1, index));
    scrollTo(i * step + thumbWidth / 2 - list.width / 2);
  }

  Keys.onEscapePressed: closeRequested()
  Keys.onLeftPressed: centerOn(centerIndex - 1)
  Keys.onRightPressed: centerOn(centerIndex + 1)
  Keys.onReturnPressed: apply(centerIndex)

  FolderListModel {
    id: wallpapers
    folder: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers"
    nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
    showDirs: false
    sortField: FolderListModel.Name
    onStatusChanged: root.tryPosition()
  }

  Rectangle {
    anchors.fill: parent
    color: Theme.backgroundLight
    radius: Theme.boxRadius

    ListView {
      id: list
      anchors.fill: parent
      anchors.margins: root.padding
      orientation: ListView.Horizontal
      spacing: root.gap
      clip: true
      model: wallpapers

      // lets the first and last wallpaper reach the centre
      leftMargin: (width - root.thumbWidth) / 2
      rightMargin: (width - root.thumbWidth) / 2

      NumberAnimation {
        id: scrollAnim
        target: list
        property: "contentX"
        duration: 300
        easing.type: Easing.OutCubic
      }

      delegate: Item {
        id: cell
        required property int index
        required property url fileUrl

        width: root.thumbWidth
        height: list.height

        // 0 at the centre, 1 one slot away (or further)
        readonly property real distance: Math.min(1, Math.abs(x + width / 2 - (list.contentX + list.width / 2)) / root.step)

        BarButton {
          anchors.centerIn: parent
          implicitWidth: root.thumbWidth
          implicitHeight: root.thumbHeight
          hPadding: 0
          baseColor: cell.index === root.centerIndex ? Theme.accent : "transparent"
          scale: 1.1 - 0.2 * cell.distance
          opacity: 1 - 0.4 * cell.distance

          onClicked: {
              root.apply(cell.index);
              root.centerOn(cell.index);   // first click centres it, second applies
          }

          Image {
            width: root.thumbWidth - Theme.boxRadius
            height: root.thumbHeight - Theme.boxRadius
            source: cell.fileUrl
            sourceSize: Qt.size(root.thumbWidth, root.thumbHeight)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }
        }
      }
    }

    // declared after the list so it sits on top and gets the wheel first
    MouseArea {
      anchors.fill: list
      acceptedButtons: Qt.NoButton      // clicks and drags pass through to the list
      onWheel: event => {
        const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
        const base = scrollAnim.running ? scrollAnim.to : list.contentX;
        root.scrollTo(base - delta * root.wheelSpeed);
        event.accepted = true;
      }
    }
  }
}
