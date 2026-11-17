# Quickshell bar config: project context

Personal Quickshell (QML) desktop shell for Hyprland on Arch Linux. Currently a single top bar per monitor.

## Keep this file up to date

This file is the project's memory between sessions. Maintain it as you work:
- When a decision is made (architecture, convention, naming), record it here.
- When a component or service is added, renamed or removed, update the inventory below.
- When a bug's cause turns out to be non-obvious, add it to "Gotchas".
- When a task is finished or a new one is planned, update "Status / next steps".
- Keep it concise. Replace outdated info instead of appending contradictions.
- Inventory verified against the files on 2026-11-17. `layouts/Bar.qml` holds the per-monitor bar.

## User preferences

- Keep answers brief.
- Always use braces for `if` statements, even single-line ones. Never write a brace-less `if`.
- Prefers reusing shared components (especially `BarButton`) for consistent styling.

## Layout and imports

- Config root = the folder containing `shell.qml`. `import qs` = root, `import qs.services` = `services/`, etc. Subfolders are not included automatically.
- Folders are lowercase (`services/`, `components/`, `widgets/`, `scripts/`, `assets/`); QML type files are PascalCase.
- Every file that uses `Theme` or other singletons needs `import qs.services`; same for `qs.components`.
- Formatter: `qmlformat` via conform.nvim in LazyVim (on Arch: `/usr/lib/qt6/bin/qmlformat`), with the indent width taken from `shiftwidth` (2 spaces).

## Conventions

- Prefer declarative bindings over imperative assignments. Assigning to a bound property permanently removes its binding.
- One source of truth: write to the singleton (e.g. `Idle.inhibited = ...`), never to the bound property.
- Components that wrap content must expose `implicitWidth`/`implicitHeight`. A plain `Item` or `Rectangle` root is 0×0; a `Row`/`RowLayout` root sizes itself.
- No `anchors` on children of Layouts; use `Layout.*`. Don't bind a child's `height` to `parent.height` when the parent's height derives from the child (binding loop).
- Reusable inputs use the "value in, signal out" pattern (`value: X` plus `onMoved: v => ...`) and never assign their own `value`.
- Numbers in the bar are padded (`padStart`) or measured with `TextMetrics` so widths don't jitter. The font is JetBrainsMono Nerd Font (monospace).
- Commands: `Quickshell.execDetached([...])`. Each array element is one argument, with no shell quoting. Use `["sh", "-c", "..."]` only when shell syntax (`&`, `&&`, pipes) is needed.
- Hover-to-expand: animate the width of a clipping wrapper `Item`, not the window. Expansions grow to the left (`layoutDirection: Qt.RightToLeft`) because the right section is anchored right.
- Translucency: draw opaque colours and apply `opacity: Theme.opacity` plus `layer.enabled: true` on a container (group opacity), so stacked elements don't darken each other.

## Components (`components/`)

- **BarButton**: chrome only (background, hover, click, padding). `default property alias content` is a centred `Row`, so it holds any children (`spacing` aliases that Row). Props: `baseColor` (set this, never `color`; hover brightens it with `Qt.tint`, and transparent buttons get an accent tint), `hPadding`, readonly `hovered`, `signal clicked(int button)` (left/right/middle). Width = max(26, content + padding).
- **IconButton**: BarButton plus a Label. Aliases `icon`, `iconColor`, `bold`. Use it for single-glyph or short-text buttons.
- **ImageButton**: BarButton plus an `IconImage`. Aliases `source`, `size`. Use it for the tray and app icons.
- **Label**: a `Text` with Theme font, colour, size 14 and vertical centring, plus a `bold` prop.
- **IconLabel**: a Row of a value Label and an icon Label (icon on the right, accent colour). Props: `text`, `icon`, `color`, `iconColor`.
- **HoverReveal**: `trigger` (alias to a slot's `data`, always visible) plus default content revealed on hover. Props: `keepOpen` (e.g. `slider.dragging`, or the enclosing BarButton's `hovered`), `revealLeft`, `spacing`, `duration`; readonly `expanded`. The revealed `Row` keeps its natural width while a clipping `Item` animates, so nothing squashes.
  - Rule: several different actions → several buttons inside a HoverReveal (power menu). A single action → one BarButton containing a HoverReveal with Labels/IconLabels (system stats).
  - Non-visual children (a `WheelHandler`) must be written as `data: WheelHandler { ... }`, or the default property puts them inside the revealed row.
- **StyledSlider**: custom slider. `value` (0..1, bound), `signal moved(real)`, readonly `dragging`, colour props. It clamps its output.
- **WidgetBox**: a box around grouped widgets. `default property alias content: row.data`. Inset-shadow version: blurred ring masked with MultiEffect (optional).

## Services (`services/`, all `pragma Singleton` with a `Singleton` root)

- **Theme**: pywal colours from `~/.cache/wal/colors.json` via `FileView` (`watchChanges`, `onFileChanged: reload()`, `onLoaded`). Semantic names: background, foreground, muted (color8), emphasis (color15), error (1), success (2), warning (3), accent (4), secondary (5), info (6), active (5), plus `colors` (raw), `font`, `opacity`, `boxRadius`.
- **Audio**: PipeWire default sink. `volume`, `muted`, `setVolume()` (clamped 0..1), `toggleMute()`. Requires `PwObjectTracker`.
- **Media**: MPRIS `player` (the playing one, else the first), `appIcon` (via `DesktopEntries` + `Quickshell.iconPath`).
- **NightLight**: hyprsunset over `hyprctl hyprsunset temperature N` / `identity`. `active`, `temperature`, `warmth` (0..1 for the slider), `setWarmth()`, `toggle()`; throttled to 50 ms. Needs `exec-once = hyprsunset`.
- **Idle**: `inhibited` bool. Each bar has its own `IdleInhibitor { window: QsWindow.window; enabled: Idle.inhibited }`, because inhibitors need a visible surface.
- **SysStats**: runs `scripts/sysstats.sh` every 2 s (one process, hwmon sensors found by name). `cpu`, `ram`, `gpu`, `vram` (0..1), `cpuTemp`, `gpuTemp` (°C), `hasGpu`, `netRx`/`netTx` (bytes/s). Supports AMD (sysfs) and NVIDIA (nvidia-smi). The script prints cumulative `netrx`/`nettx` summed over the real interfaces (lo/veth/docker/br-/virbr/tun/tailscale skipped); the service turns them into rates with `Date.now()` deltas, not the timer interval.
- **Time**: clock source used by Clock.
- **Format**: `pct(v)`, `deg(t)` (number only; the icon comes from IconLabel), `bytes(bps)`.

## Widgets (`widgets/`)

HyprlandWorkspaces (Hyprland, filtered per monitor, IconButton with `baseColor` for urgent/active), Clock, PowerMenu (HoverReveal of IconButtons: poweroff trigger, reboot, logout `hl.dsp.exit()`, lock+suspend), IdleButton, SystemTrayWidget (`SystemTray.items`, ImageButton, right-click → `QsMenuAnchor`), AudioMenu (app icon, prev/play/next, title elided at 200 px), VolumeControl and NightLightControl (HoverReveal with `keepOpen: slider.dragging`, slider plus a fixed-width value button), Bongocat (`AnimatedImage` that plays while music plays; wrapped in an Item for sizing).

The three stats menus are each one BarButton wrapping a HoverReveal of IconLabels (`spacing: 10`, `keepOpen: root.hovered`), red when hot (>85 % or >80 °C):
- **CpuStatsMenu**: cpu % → temp, RAM. Click opens `alacritty -e htop`.
- **GpuStatsMenu**: `visible: SysStats.hasGpu`; gpu % → temp, VRAM.
- **NetworkStatsMenu**: connection icon (wired preferred, else wifi, else "no network", muted) → rx, tx via `Format.bytes`. No click action — nm-connection-editor isn't installed.

## Gotchas learned

- A binding that throws keeps its last value. E.g. `a || brokenRef` stays `true` forever after a ReferenceError.
- Misspelled or missing properties evaluate to `undefined` silently ("Unable to assign [undefined] to ..."); check names and case.
- `XMLHttpRequest` can't read `file://` without `QML_XHR_ALLOW_FILE_READ`; use `FileView`.
- `MouseArea.containsMouse` needs `hoverEnabled: true`.
- Delegate ids are per instance; ids from other files aren't visible.
- `Image`/`AnimatedImage` implicit size can't be set; wrap them in an `Item`.
- Nerd Font "Mono" glyphs can overflow or clip, and their centring is off. Use the "Propo" variant or offsets. Icons above U+FFFF use `"\u{F05AA}"` or surrogate pairs.
- A single `PanelWindow` can't draw shadows or blobs outside its bounds, and a `PopupWindow` can't merge visually with the bar.
- Icon lookup: the theme comes first, then hicolor and pixmaps. Set `QS_ICON_THEME` (e.g. Papirus-Dark) or use qt6ct.
- A restart of `qs` is sometimes needed after adding new singletons or scripts.
- Unverified: some Nerd Font codepoints, `DeviceType` enum names, and `anchor.item` availability depend on versions. Check the docs or log values.

## Status / next steps

Done (2026-11-17): the BarButton/IconButton/ImageButton split with all widgets migrated, Label/IconLabel/HoverReveal, and SysStatsMenu replaced by CpuStatsMenu/GpuStatsMenu/NetworkStatsMenu.

- `kitty` and `btop` are not installed; the stats buttons open `alacritty -e htop` instead. Change the commands if btop is installed later.
- Later: a Caelestia-style single fullscreen window per screen (input `mask: Region`, separate exclusion-zone windows) to allow inverted corners and SDF "blob" merging of the bar and drawers.
