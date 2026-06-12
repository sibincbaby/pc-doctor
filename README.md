# 🩺 pcdoc — Linux laptop health & anti-freeze toolkit

A single-file Bash CLI to **diagnose, clean, and de-freeze** a Linux dev laptop.

Built for the common pain of a **low-RAM machine (8–16 GB)** that locks up when
you run a heavy build (Gradle/Android/Flutter/Java) alongside a browser with many
tabs and an editor. `pcdoc` shows you what's wrong and applies the fixes that
actually stop the freezes.

Works on **Debian / Ubuntu / Mint (apt), Fedora (dnf), Arch (pacman), openSUSE
(zypper)**. Read-only views need no root; every change asks before it runs.

```
🩺  PC DOCTOR    my-laptop · apt · 2 hours, 3 minutes
────────────────────────────────────────────────────────────
  RAM avail: 42%   Disk used: 86%   zram: on   earlyoom: on
────────────────────────────────────────────────────────────
  VIEW
   s)  Full status report
   w)  Live memory monitor
   d)  Explore disk usage in home

  CLEAN
   r)  Scan ALL reclaimable space (read-only)
   1)  Reclaim disk space (caches/trash/pkg/journal/snaps/coredumps)
   2)  Docker cleanup (images / volumes)

  OPTIMIZE (stop the freezes)
   A)  Apply FULL anti-freeze stack (zram+swappiness+earlyoom+gradle)
   7)  Enable zram (compressed RAM swap)
   8)  Tune earlyoom (act earlier)
   9)  Cap Gradle build memory
   0)  Tune swappiness
```

## Install

```bash
git clone https://github.com/sibincbaby/pc-doctor.git
cd pc-doctor
./install.sh          # symlinks pcdoc into ~/.local/bin
# or system-wide:
sudo ./install.sh -g  # /usr/local/bin
```

Then run `pcdoc` from anywhere. Uninstall with `./install.sh -u`.

> No-install option: it's one file — `chmod +x pcdoc && ./pcdoc`.

## Usage

```bash
pcdoc            # interactive menu
pcdoc status     # full status report (specs, RAM, disk, thermals, top hogs, OOM history)
pcdoc scan       # list ALL reclaimable space, read-only
pcdoc watch      # live RAM + swap monitor (great to run during a build)
pcdoc tune       # apply the full anti-freeze stack (guided, asks before each step)
pcdoc --help
```

## What the "anti-freeze stack" does

Most freezes on a low-RAM laptop are **memory exhaustion → swap thrashing**: RAM
fills, the kernel dumps pages to slow disk swap, and the UI locks until something
is killed. The stack attacks that on four fronts (menu `A` / `pcdoc tune`):

| Fix | What it does | Why it helps |
|-----|--------------|--------------|
| **zram** (7) | Adds compressed swap *inside RAM* (zstd, 50% of RAM) at top priority | ~3× faster than disk swap — absorbs spikes without the freeze |
| **swappiness** (0) | Sets `vm.swappiness=100` when zram is on (else 10) | Moves cold pages into fast zram *early*, before the wall |
| **earlyoom** (8) | Acts at **15% free RAM**, kills a **browser tab first**, never the desktop/build/editor | A tab quietly reloads instead of a lockup ending in a random kill |
| **Gradle cap** (9) | Caps the global Gradle JVM to `-Xmx2g` | A build can't grab all your RAM (check per-project `gradle.properties` too) |

The earlyoom config it writes:

```
EARLYOOM_ARGS="-m 15,10 -s 90,95 -r 60 \
  --avoid ^(Xorg|Xwayland|cinnamon|gnome-shell|kwin_x11|kwin_wayland|plasmashell|xfwm4|mutter|mate-panel|sway|systemd|systemd-logind|sshd|dbus-daemon|java|code)$ \
  --prefer ^(chrome|chromium|brave|firefox|opera|vivaldi|msedge)$"
```

## What it cleans (menu `1` / `2`)

`pcdoc scan` inventories everything first (read-only) with size + safety labels:
browser caches, thumbnails, Trash, npm/pip/Gradle caches, package-manager
archives, systemd journal, coredumps, old snap revisions, old kernels, and Docker.

- **Safe** items regenerate automatically; cleaned only after a per-item `y/N`.
- **Docker volumes** are flagged `DATA` and **never** auto-deleted — they may hold
  databases. Image/build-cache pruning is offered separately and safely.

## Safety

- Read-only views (`status`, `scan`, `watch`) touch nothing.
- Every destructive or privileged action **previews the size and asks first**.
- Config changes back up the original (`earlyoom.bak`, `gradle.properties.bak`)
  and persist cleanly (`/etc/sysctl.d/99-pcdoc.conf`).
- Trash is emptied via `gio trash --empty` (respects the desktop trash spec).

## Requirements

Bash, `coreutils`, `util-linux` (`swapon`, `zramctl`), `systemd`. Optional but
recommended: `lm-sensors` (temperatures), `earlyoom`, `zram-tools`
(Debian) or `systemd-zram-generator` (Fedora/Arch). `pcdoc` installs the
missing optimization packages for you when you run those actions.

## License

MIT — see [LICENSE](LICENSE).
