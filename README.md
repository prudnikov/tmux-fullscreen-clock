# tmux-fullscreen-clock

Shows a clock in tmux only while macOS hides its own: when your terminal is in full screen.

Outside full screen, the menu bar already shows the time, so the clock stays out of the way.

## How it works

A full screen app on macOS gets its own Space, and macOS never shows the desktop there.
A small background watcher checks every few seconds whether Finder's desktop window is on
screen, and stores the answer in the tmux option `@fullscreen` (`1` or `0`).
When it changes, the status line is redrawn right away.

- No special macOS permissions are needed: it only reads window positions.
- One watcher runs per tmux server. Reloading your config replaces it, and it stops when
  tmux exits.

## Installation

With [TPM](https://github.com/tmux-plugins/tpm):

```tmux
set -g @plugin 'prudnikov/tmux-fullscreen-clock'
```

Then press `prefix` + `I` to install.

## Usage

### The placeholder

Put `#{fullscreen_clock}` in `status-right` or `status-left`:

```tmux
set -g status-right '#{fullscreen_clock}'
```

It shows the clock in full screen and nothing otherwise.
Set `status-right` **before** the TPM `run` line, because the plugin replaces the
placeholder when it loads.

### The option, for your own blocks

`#{@fullscreen}` is `1` in full screen. Use it to show anything you like, styled your way.
This works anywhere in your config, before or after the TPM line:

```tmux
set -g status-right '#{?#{==:#{@fullscreen},1},#[fg=black#,bg=yellow] %H:%M ,}'
```

Inside `#{?...}`, write commas as `#,`.

## Options

| Option | Default | Meaning |
|---|---|---|
| `@fullscreen_clock_format` | `%a %d %b %H:%M` | Clock format for the placeholder (see `man strftime`) |
| `@fullscreen_clock_interval` | `3` | Seconds between full screen checks |

```tmux
set -g @fullscreen_clock_format '%H:%M'
```

The clock text updates with tmux's `status-interval` (15 seconds by default).

## Limitations

- **macOS only.** On other systems `@fullscreen` stays `0` and the clock stays hidden.
- It checks whether *any* app is in full screen on the current Space, not your terminal
  specifically. In practice the tmux status line is only visible when the terminal is.
- If you hide desktop icons with `defaults write com.apple.finder CreateDesktop false`,
  Finder has no desktop window and the clock always shows.
- It relies on how macOS draws full screen Spaces, which Apple could change.

## Developing locally

Load the plugin from a local folder instead of GitHub, in `tmux.conf`:

```tmux
run-shell ~/Code/prudnikov/tmux-fullscreen-clock/fullscreen-clock.tmux
```

## License

MIT, see [LICENSE](LICENSE).
