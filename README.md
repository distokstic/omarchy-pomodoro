# Pomodoro

A minimal Pomodoro timer for omarchy-shell (Omarchy 4.6+): just the countdown, floating in a screen corner. Semi-transparent, click-through and themed, so it never gets in the way. Controlled by keybinds, no bar widget.

![On the desktop](preview.png)

- **Accent colour** while working, **neutral** during breaks; dimmed while paused.
- 25 min work / 5 min break by default, with a notification on each switch.
- Settings reload on save, no restart.

## Install

    git clone https://github.com/distokstic/omarchy-pomodoro.git ~/.config/omarchy/plugins/io.github.distokstic.pomodoro
    omarchy-shell shell rescanPlugins

## Usage

Bind keys to the IPC target, e.g. in Hyprland:

    omarchy-shell pomodoro toggle   # start / pause
    omarchy-shell pomodoro reset
    omarchy-shell pomodoro skip     # switch work/break
    omarchy-shell pomodoro move     # cycle screen position
    omarchy-shell pomodoro hide     # show / hide

## Configuration

`config.json` in the plugin folder:

| key | default | meaning |
|---|---|---|
| `workMinutes` | 25 | work length |
| `breakMinutes` | 5 | break length |
| `scale` | 1 | size multiplier (0.3–4) |
| `position` | `bottom-right` | `top-left`, `top`, `top-right`, `bottom-right`, `bottom`, `bottom-left`, `center` |
| `margin` | 24 | distance from the screen edge, px |
| `opacity` | 0.45 | background opacity (0–1) |

## Dependencies

`notify-send` (libnotify) for the phase-change notification.

## Removal

    rm -rf ~/.config/omarchy/plugins/io.github.distokstic.pomodoro
    omarchy-shell shell rescanPlugins

Also remove its entry from `plugins` in `~/.config/omarchy/shell.json` if present.

## License

MIT
