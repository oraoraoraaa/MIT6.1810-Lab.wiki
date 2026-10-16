# Preface

This wiki page keeps a record of some useful debugging tricks and skills.

# Table of Contents

- [gdb](#gdb)

  - [Useful GDB Commands for xv6 Debugging](#useful-gdb-commands-for-xv6-debugging)
  - [Set up and Use `gdb` in Mac OS](#set-up-and-use-gdb-in-mac-os)
    - [`riscv64-elf-gdb` Setup](#riscv64-elf-gdb-setup)
    - [Connect to `qemu`](#connect-to-qemu)
  - [Add a Breakpoint at User File](#add-a-breakpoint-at-user-file)

- [qemu](#qemu)

# gdb

## Useful GDB Commands for xv6 Debugging

> **USEFUL GDB COMMANDS FOR XV6 DEBUGGING**
>
> ![supermarket](https://github.com/user-attachments/assets/71057134-e0f2-40a3-b7e1-ba3d40b2b588)

- `break <location> [if condition]` or `b <location> [if condition]`: Set a breakpoint at the location with optional condition. The location could be either address, function name, or line in a file (`b file.c:45 if variable==5` will set a breakpoint at source file `file.c` line 45 and stop if `variable` equals to `5`).
- `add-symbol-file <file_path>`: Add all symbol (variables, functions, ...) in the file and it can be used in `gdb`. See [Add a Breakpoint at User File](#add-a-breakpoint-at-user-file) for more information.
- `backtrace` or `bt`: Show call stack
  - `frame <frame_number>`: Select a stack frame in the `backtrace` list
  - `info frame` or `i frame`: Show information of selected frame (current frame by default)
- `info breakpoints` or `i b`: List all breakpoints
- `info registers` or `i r`: List all registers
- `step` or `s`: Execute one line of source code
- `stepi` or `si`: Execute one assembly instruction
- `next` or `n`: Execute next line (step over function calls)
- `continue` or `c`: Continue execution
- `print <variable_name>` or `p <variable_name>`: Print variable value
- `examine <address>` or `x <address>`: Examine memory contents at a specified address.

> **NFS Formatting**
>
> `x/NFS address` specifies a repeat count, display format, and unit size (the GDB manual calls these `nfu`). `print` uses `p/F expression` for the display format; it does not accept the repeat count and unit size in the same way. For example, `x/4xw address` examines four 32-bit words in hexadecimal, while `p/x value` prints one expression in hexadecimal.
>
> N : The number of units to display. If omitted, GDB defaults to 1.
>
> F : The display format. Common formats include:
>
> - x: hexadecimal (default if omitted)
> - d: decimal
> - u: unsigned decimal
> - o: octal
> - t: binary
> - a: address
> - i: instruction
> - s: string
> - c: character
>
> S : The unit size. Common sizes include:
>
> - b: byte (1 byte)
> - h: halfword (2 bytes)
> - w: word (4 bytes) (default if omitted)
> - g: giant word (8 bytes)

- `set $reg = value`: Set register value (useful for testing)

- `layout src`: Displays the source code and the GDB command window.
- `layout asm`: Displays the assembly code and the GDB command window.
- `layout split`: Displays the source code, assembly code, and the GDB command window, typically with source and assembly side-by-side.
- `layout regs`: Displays the register window along with either the source window (if in `src` layout) or the assembly window (if in `asm` or `split` layout), and the GDB command window.
- `layout next`: Cycles to the next available layout configuration.
- `layout prev`: Cycles to the previous available layout configuration.
- `focus <window_name>`: Changes the active window for scrolling. window_name can be `src`, `asm`, `regs`, `next`, or `prev`.
- `info win`: Lists and provides the size of all displayed windows.
- `tui reg type`: Sets the layout of the register window (e.g., `general`, `float`, `system`).
- `winheight <val>`: Sets the height of the active window.

- `apropos <keyword>`: Searches the descriptions of all commands for a given keyword. Use it to discover commands when you don't know the exact name.

## Set up and Use `gdb` in Mac OS

> **SET UP AND USE GDB IN MAC OS**
>
> ![kobe](https://github.com/user-attachments/assets/d9f312c0-2c2e-4345-b044-7eb15e52bb45)

### `riscv64-elf-gdb` Setup

Follow the instructions in the [official website](https://pdos.csail.mit.edu/6.1810/2025/tools.html).

In the setting of `$PATH` step, note that if you use `homebrew` to install, the `bin` will be in `/opt/homebrew/Cellar/riscv-gnu-toolchain/main/bin`. You can go to `/opt/homebrew/Cellar` to see other installed packages.

Unfortunately, `gdb` is not included in the `riscv-tools` package in the default installation for Mac OS. Run:

```shell
brew search riscv
```

to search for all the available packages, you are likely to see:

```shell
╰─ brew search riscv
==> Formulae
riscv/riscv/riscv-gnu-toolchain ✔    riscv/riscv/riscv-pk ✔               riscv64-elf-gcc
riscv/riscv/riscv-isa-sim ✔          riscv/riscv/riscv-tools ✔            riscv64-elf-gdb ✔
riscv/riscv/riscv-openocd            riscv64-elf-binutils
```

Install that `gdb` package, then try to run `riscv64-elf-gdb`. If the bin is automatically added to `$PATH`, that would be ready to go.

If you still encounter the problem of `command not found`, manually add `/opt/homebrew/Cellar/riscv64-elf-gdb/16.3/bin` to the path by adding the following line to your shell configuration file (e.g., `~/.zshrc` or `~/.bash_profile`):

```bash
export PATH="/opt/homebrew/Cellar/riscv64-elf-gdb/16.3/bin:$PATH"
```

Then reload your shell configuration:

```bash
source ~/.zshrc
```

> **DIFFERENCES BETWEEN `gdb` AND `riscv64-elf-gdb`**
>
> The regular `gdb` is designed to debug programs for your host machine (in this case, macOS on ARM64 architecture).
>
> `riscv64-elf-gdb` is a cross-debugger specifically built to debug RISC-V 64-bit programs. It understands:
>
> - RISC-V assembly instructions
> - RISC-V register names and conventions
> - RISC-V memory layout and addressing
> - ELF files compiled for RISC-V target
>
> A debugger invoked as `gdb` can also debug xv6 if that build supports the RISC-V target (for example, a suitable multiarch build). Connecting to QEMU does not add architecture support to a host-only GDB build.

### Connect to `qemu`

Run `make qemu-gdb` in the xv6 project directory. This starts QEMU in debug mode and waits for a GDB connection. Then, in another terminal window, navigate to the same xv6 directory and connect GDB to the running QEMU instance.

**Important**: Make sure you're in the xv6 project directory when running both commands, as GDB needs access to the symbol files.

In one terminal window:

```bash
$ make qemu-gdb
*** Now run 'gdb' in another window.
qemu-system-riscv64 -machine virt -bios none -kernel kernel/kernel -m 128M -smp 3 -nographic -global virtio-mmio.force-legacy=false -drive file=fs.img,if=none,format=raw,id=x0 -device virtio-blk-device,drive=x0,bus=virtio-mmio-bus.0 -S -gdb tcp::25501
```

In another terminal window, navigate to the xv6 directory and run:

```bash
$ riscv64-elf-gdb
(gdb) target remote :25501
```

**Note**: The correct command is `riscv64-elf-gdb` followed by `target remote :25501` in the GDB prompt, not `riscv64-elf-gdb target remote :25501` as a single command.

If you see the following message, it indicates that the connection succeeded:

```bash
$ riscv64-elf-gdb
GNU gdb (GDB) 16.3
Copyright (C) 2024 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.
Type "show copying" and "show warranty" for details.
This GDB was configured as "--host=aarch64-apple-darwin25.0.0 --target=riscv64-elf".
Type "show configuration" for configuration details.
For bug reporting instructions, please see:
<https://www.gnu.org/software/gdb/bugs/>.
Find the GDB manual and other documentation resources online at:
    <http://www.gnu.org/software/gdb/documentation/>.

For help, type "help".
Type "apropos word" to search for commands related to "word"...
(gdb) target remote :25501
Remote debugging using :25501
The target architecture is set to "riscv:rv64".
warning: No executable has been specified and target does not support
determining executable automatically.  Try using the "file" command.
0x0000000000001000 in ?? ()
(gdb)
```

To load the kernel symbols for better debugging, run:

```bash
(gdb) file kernel/kernel
```

This will load the kernel's symbol table, allowing you to set breakpoints using function names and see meaningful stack traces.

## Add a Breakpoint at User File

`file kernel/kernel` loads kernel symbols, so GDB initially cannot resolve user-program function names. Load the user executable's symbols with `add-symbol-file` to resolve those names; symbol loading does not require the program to be running. Actually inserting and hitting a breakpoint also requires the corresponding user virtual address to be accessible in the appropriate process context. Different xv6 user programs reuse virtual addresses, so take care to stop in the intended process.

To debug a user program, you need to add its symbol file to GDB:

```bash
(gdb) add-symbol-file user/_attack
add symbol table from file "user/_attack"
Reading symbols from user/_attack...
(gdb) b attack.c:24
Breakpoint 1 at 0x3a: file user/attack.c, line 24.
(gdb)
```

The above example shows setting a breakpoint in the user program `user/attack.c` at line 24.

> **WHAT IS A SYMBOL FILE?**
>
> A symbol file contains debugging information that maps between:
>
> - Source code (function names, variable names, line numbers)
> - Memory addresses and assembly instructions
> - Data types and structures
>   When you compile with the `-g` flag (which xv6 does), this debugging information is embedded in the executable file.

For the command syntax above, see the official GDB manual: [breakpoints](https://sourceware.org/gdb/current/onlinedocs/gdb.html/Set-Breaks.html) and [examining memory](https://sourceware.org/gdb/current/onlinedocs/gdb.html/Memory.html).

# qemu

## Useful QEMU commands

> **USEFUL QEMU COMMANDS**
>
> ![eggrice](https://github.com/user-attachments/assets/caab2f6d-e231-4915-a4eb-abf66288e06f)

- `ctrl a` + `c`: Enter the monitor window and accept commands.
- `info mem`: Print the page table according to the current `satp` value.
