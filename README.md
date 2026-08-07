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

USB-to-serial adapters appear as COM ports. MSYS2 maps these to
`/dev/ttyS*` device nodes where the number is one less than the COM
port number (e.g. COM5 → `/dev/ttyS4`).

```
picocom -b 115200 -f x /dev/ttyS4
```

If this fails with `Permission denied`, another process has the port
open exclusively.

For all command line options:

```
picocom --help
```

### Automatic port reconnection

If the port disconnects (adapter unplugged, or suspended by Windows
power management), picocom reconnects automatically:

    ** Port disconnected. Reconnecting... **
    ** Reconnected. **

Press `C-c` to cancel reconnection and exit.

### Example: sending ASCII files to a target machine

```
./picocom --baud 115200 --flow x --imap crcrlf --send-cmd "sed -z 's/\n/\r/g'" /dev/ttyS4
```

`--imap crcrlf` maps incoming CR to CR+LF for correct display.
`--send-cmd` converts LF to CR in sent ASCII files, matching what most
target machines expect as a line terminator. Use `C-a C-s` to
send an ASCII file.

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
