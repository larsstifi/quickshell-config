pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property real cpu: 0          // 0..1
  property real ram: 0
  property real gpu: 0
  property real vram: 0
  property real cpuTemp: 0      // °C
  property real gpuTemp: 0
  property bool hasGpu: false
  property real netRx: 0        // bytes/s
  property real netTx: 0

  property real lastTotal: 0
  property real lastIdle: 0
  property real lastRx: 0
  property real lastTx: 0
  property real lastStamp: 0

  Process {
    id: proc
    command: ["sh", Quickshell.shellDir + "/scripts/sysstats.sh"]
    stdout: StdioCollector {
      onStreamFinished: {
        root.parse(text);
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: proc.running = true
  }

  function parse(raw) {
    const v = {};
    for (const line of raw.trim().split("\n")) {
      const parts = line.trim().split(/\s+/);
      if (parts[0] === "cpu") {
        const n = parts.slice(1).map(Number);
        const idle = n[3] + n[4];                     // idle + iowait
        const total = n.reduce((a, b) => a + b, 0);
        if (root.lastTotal > 0) {
          root.cpu = 1 - (idle - root.lastIdle) / (total - root.lastTotal);
        }
        root.lastTotal = total;
        root.lastIdle = idle;
      } else {
        v[parts[0]] = Number(parts[1]);
      }
    }

    // cumulative counters -> rates, using the real elapsed time
    if (v.netrx !== undefined) {
      const now = Date.now();
      const dt = (now - root.lastStamp) / 1000;
      if (root.lastStamp > 0 && dt > 0) {
        root.netRx = Math.max(0, (v.netrx - root.lastRx) / dt);
        root.netTx = Math.max(0, (v.nettx - root.lastTx) / dt);
      }
      root.lastRx = v.netrx;
      root.lastTx = v.nettx;
      root.lastStamp = now;
    }

    root.ram = 1 - v.MemAvailable / v.MemTotal;
    root.cpuTemp = (v.cputemp ?? 0) / 1000;
    root.hasGpu = v.gpubusy !== undefined;
    if (root.hasGpu) {
      root.gpu = v.gpubusy / 100;
      root.vram = v.vramused / v.vramtotal;
      root.gpuTemp = v.gputemp / 1000;
    }
  }
}
