// services/Format.qml
pragma Singleton
import Quickshell

Singleton {
  function pct(v) {
    return String(Math.round(v * 100)).padStart(3, " ") + "%";
  }

  // number only; the icon comes from IconLabel
  function deg(t) {
    return String(Math.round(t)).padStart(3, " ") + "°";
  }

  function bytes(bps) {
    if (bps >= 1048576) {
      return (bps / 1048576).toFixed(1).padStart(5, " ") + "M";
    }
    if (bps >= 1024) {
      return (bps / 1024).toFixed(0).padStart(5, " ") + "K";
    }
    return bps.toFixed(0).padStart(5, " ") + "B";
  }
  function time(seconds) {
    const s = Math.max(0, Math.floor(seconds));
    const h = Math.floor(s / 3600);
    const m = Math.floor((s % 3600) / 60);
    const sec = String(s % 60).padStart(2, "0");
    if (h > 0) {
      return h + ":" + String(m).padStart(2, "0") + ":" + sec;
    }
    return m + ":" + sec;
  }
}
