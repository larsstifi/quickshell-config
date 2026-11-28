import QtQuick
import Quickshell
import Quickshell.Networking
import qs.components
import qs.services

BarButton {
  id: root

  readonly property var device: {
    const devs = Networking.devices.values;
    const wired = devs.find(d => d.type === DeviceType.Wired && d.connected);
    if (wired) {
      return wired;
    }
    return devs.find(d => d.type === DeviceType.Wifi && d.connected) ?? null;
  }

  readonly property string deviceIcon: {
    if (!root.device) {
      return "\u{F05AA}";   // wifi off
    }
    if (root.device.type === DeviceType.Wired) {
      return "\uef09";
    }
    return "\uf1eb";
  }

  HoverReveal {
    keepOpen: root.hovered
    spacing: 10

    trigger: IconLabel {
      icon: root.deviceIcon
      iconColor: root.device ? Theme.accent : Theme.muted
    }

    IconLabel {
      text: Format.bytes(SysStats.netRx)
      icon: "\uf019"
      color: root.device ? Theme.accent : Theme.muted
      iconColor: root.device ? Theme.accent : Theme.muted
    }

    IconLabel {
      text: Format.bytes(SysStats.netTx)
      icon: "\uf093"
      color: root.device ? Theme.accent : Theme.muted
      iconColor: root.device ? Theme.accent : Theme.muted
    }
  }
}
