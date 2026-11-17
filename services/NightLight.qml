pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root

  property bool active: false
  property int temperature: 4500
  readonly property int minTemp: 2500     // warmest
  readonly property int maxTemp: 6500     // neutral
  // slider value: 0 = neutral, 1 = warmest
  readonly property real warmth: (maxTemp - temperature) / (maxTemp - minTemp)

  function setWarmth(w) {
    temperature = Math.round(maxTemp - w * (maxTemp - minTemp));
    active = true;
  }

  function toggle() {
    active = !active;
  }

  function apply() {
    if (active) {
      Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(temperature)]);
    } else {
      Quickshell.execDetached(["hyprctl", "hyprsunset", "identity"]);
    }
  }

  onActiveChanged: apply()
  onTemperatureChanged: {
    if (!throttle.running) {
      throttle.start();
    }
  }

  // limit hyprctl calls while dragging to ~20 per second
  Timer {
    id: throttle
    interval: 50
    onTriggered: root.apply()
  }

  Component.onCompleted: apply()
}
