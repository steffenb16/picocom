![[Picocom][]](assets/picocom-logo.png)

This is a **Windows/MSYS2 port** of [picocom][], a minimal
dumb-terminal emulation program. For general documentation on
picocom's features, options, and usage see the
[upstream project][nick].

[picocom]: https://picocom-ng.oddbit.com
[nick]: https://github.com/npat-efault/picocom

## Windows-specific changes

- Automatic port reconnection when a USB-serial adapter is unplugged
  or suspended by Windows power management
- Correct handling of the `EACCES` error that MSYS2 returns when a
  COM port becomes inaccessible

## Building on Windows (MSYS2)

Picocom is POSIX/termios-based. On Windows, build inside an MSYS2 shell.

Open an `MSYS` shell (not `MINGW64`, `UCRT64`, or PowerShell), then:

```
pacman -S --needed base-devel gcc git
make -f Makefile.msys
```

`Makefile.msys` disables config-file support by default. To enable it
(requires `libconfuse`):

```
make -f Makefile.msys FEATURE_CONFIGFILE=1
```

#### Troubleshooting

If you accidentally use a MinGW-targeted toolchain, the build will fail
early with a clear error message. Verify the toolchain target with:

```
gcc -dumpmachine
```

An MSYS shell should report a target containing `msys`
(for example, `x86_64-pc-msys`).

## Using picocom on Windows

The project launch scripts use `CRABAPPLE` as the Apple-1 workspace
root, the directory that contains `picocom`, `ehbasic`,
`applesoft-lite`, and the other project folders. If `CRABAPPLE` is not
set, the launch scripts derive it from their own location.

PowerShell:

```
$env:CRABAPPLE = (Get-Location).Path
```

MSYS shell:

```
export CRABAPPLE=$PWD
```

USB-to-serial adapters appear as COM ports. MSYS2 maps these to
`/dev/ttyS*` device nodes where the number is one less than the COM
port number (e.g. COM5 → `/dev/ttyS4`).

The CrabApple launchers use 230400 baud by default. To set that rate
when running picocom directly:

```
picocom -b 230400 -f n /dev/ttyS4
```

If this fails with `Permission denied`, another process has the port
open exclusively.

For all command line options:

```
picocom --help
```

### Interactive commands

All commands are prefixed by the escape key (`C-a` by default):

| Key sequence | Action |
|---|---|
| `C-a C-x` | Exit picocom (reset port) |
| `C-a C-q` | Exit picocom (no port reset) |
| `C-a C-v` | Show current port settings |
| `C-a C-h` | Show help |
| `C-a C-k` | Show available command keys |
| `C-a C-b` | Set baud rate |
| `C-a C-u` | Increase baud rate to next standard value |
| `C-a C-d` | Decrease baud rate to previous standard value |
| `C-a C-f` | Cycle flow control mode |
| `C-a C-y` | Cycle parity mode |
| `C-a C-i` | Cycle data bits |
| `C-a C-j` | Cycle stop bits |
| `C-a C-p` | Pulse DTR |
| `C-a C-t` | Toggle DTR |
| `C-a C-g` | Toggle RTS |
| `C-a C-c` | Toggle local echo |
| `C-a C-s` | Send file |
| `C-a C-r` | Receive file |
| `C-a C-l` | Toggle logging to file |
| `C-a C-w` | Send hex string |
| `C-a C-\` | Send break |

### Automatic port reconnection

If the port disconnects (adapter unplugged, or suspended by Windows
power management), picocom reconnects automatically:

    ** Port disconnected. Reconnecting... **
    ** Reconnected. **

Press `C-c` to cancel reconnection and exit.

### Example: sending ASCII files to a target machine

```
cd "$CRABAPPLE"
./picocom/picocom --baud 230400 --flow n --imap crcrlf --send-cmd "/usr/bin/bash ./picocom/send-paced.sh" /dev/ttyS4
```

`--imap crcrlf` maps incoming CR to CR+LF for correct display.
`--send-cmd` runs `send-paced.sh`, which sends the selected file one
line at a time with CR line endings. Use `C-a C-s` to send an ASCII
file. The script uses slower line pacing for `.bas` files and faster
line pacing for monitor-style files such as `.mon`. BASIC sends also
wait briefly after the last line before returning to interactive mode.
Optional chunk
pacing can be supplied as extra arguments if the serial input path drops
characters within a line, but the default BASIC behavior is line pacing
only. The `run-crabapple` launch scripts start picocom from `CRABAPPLE`,
so relative send paths such as `./ehbasic/basic.mon` are resolved from
the workspace root.

### Creating a Windows shortcut

To launch picocom directly from the Windows desktop or taskbar, create
a shortcut that starts MSYS `mintty` and runs `run-crabapple.sh`.
That launcher derives the project root, changes to it, and starts
picocom with the paced sender configured.

Example **Target**:

```
mintty.exe --hold error -t "CrabApple" -e sh -lc '"$CRABAPPLE/picocom/run-crabapple.sh"'
```

- `--hold error` keeps the mintty window open if picocom exits with an error
- `-t "CrabApple"` sets the window title
- `-e` passes the remaining arguments as the command to run inside mintty
- Adjust the serial port in `run-crabapple.sh` or `run-crabapple.ps1` to match your device

## License

Picocom, a minimal dumb-terminal emulator.

- Copyright (c) 2003-2018 Nick Patavalis.
- Copyright (c) 2023 Picocom contributors

This program is free software; you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation; either version 2 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.
