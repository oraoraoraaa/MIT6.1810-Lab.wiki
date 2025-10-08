# Preface

This wiki page keeps a record of some useful debugging tricks and skills.

# Table of Contents

- [`gdb`](#gdb)
    - [Useful GDB Commands for xv6 Debugging](#useful-gdb-commands-for-xv6-debugging)
    - [Set up and Use `gdb` in Mac OS](#set-up-and-use-gdb-in-mac-os)
        - [`riscv64-elf-gdb` Setup](#riscv64-elf-gdb-setup)
        - [Connect to `qemu`](#connect-to-qemu)
        - [Add a Breakpoint at User File](#add-a-breakpoint-at-user-file)
    - [Common Debugging Scenarios](#common-debugging-scenarios)
    - [Troubleshooting](#troubleshooting)

# `gdb`

## Useful GDB Commands for xv6 Debugging

- `info registers`: Show current register values
- `x/10i $pc`: Examine 10 instructions starting from program counter
- `backtrace` or `bt`: Show call stack
- `info breakpoints`: List all breakpoints
- `step` or `s`: Execute one line of source code
- `stepi` or `si`: Execute one assembly instruction
- `next` or `n`: Execute next line (step over function calls)
- `continue` or `c`: Continue execution
- `print variable_name`: Print variable value
- `set $reg = value`: Set register value (useful for testing)

## Set up and Use `gdb` in Mac OS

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
> The regular `gdb` is designed to debug programs for your host machine (in this case, macOS on ARM64 architecture). However, when working with MIT 6.1810 and xv6, you're debugging code that runs on the RISC-V architecture, which is a completely different instruction set.
> 
> `riscv64-elf-gdb` is a cross-debugger specifically built to debug RISC-V 64-bit programs. It understands:
> - RISC-V assembly instructions
> - RISC-V register names and conventions
> - RISC-V memory layout and addressing
> - ELF files compiled for RISC-V target
> 
> Without the RISC-V-specific debugger, you wouldn't be able to properly inspect the state of your xv6 kernel or user programs running in the QEMU RISC-V emulator.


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

> **WHAT IS A SYMBOL FILE?**
> 
> A symbol file contains debugging information that maps between:
> - Source code (function names, variable names, line numbers)
> - Memory addresses and assembly instructions
> - Data types and structures

### Add a Breakpoint at User File

`gdb` will only load kernel symbols by default when you use `file kernel/kernel`. The kernel space and user space are isolated in xv6, and user programs are not loaded initially. Since user files are not loaded and running at startup, it's not possible to directly set a breakpoint by giving a function name until the program is actually loaded into memory.

User programs in xv6 use virtual addresses, and these virtual addresses are only meaningful when the program is running. Therefore, we need to manually load the designated user program's symbol table into `gdb`.

#### Loading User Program Symbols

To debug a user program, you need to add its symbol file to GDB:

```bash
(gdb) add-symbol-file user/_attack 0x0
add symbol table from file "user/_attack" at
	.text_addr = 0x0
Reading symbols from user/_attack...
(gdb) b attack.c:24
Breakpoint 1 at 0x3a: file user/attack.c, line 24.
(gdb) 
```

The above example shows setting a breakpoint in the user program `user/attack.c` at line 24.

> **UNDERSTANDING SYMBOL FILES AND ADDRESS SPACE**
> 
> **Again, what is a symbol file?**
> 
> A symbol file contains debugging information that maps between:
> - Source code (function names, variable names, line numbers)
> - Memory addresses and assembly instructions
> - Data types and structures
> 
> When you compile with the `-g` flag (which xv6 does), this debugging information is embedded in the executable file.
> 
> **What does `add-symbol-file user/_attack 0x0` mean?**
> 
> - `add-symbol-file`: GDB command to load additional debugging symbols
> - `user/_attack`: The compiled user program containing debug symbols
> - `0x0`: The base address where symbols should be loaded
> 
> The `0x0` address is used because:
> 1. User programs in xv6 are designed to run starting from virtual address 0
> 2. The actual virtual-to-physical mapping is handled by the kernel's memory management
> 3. GDB uses this base address to calculate relative offsets for symbols

#### Debugging Workflow for User Programs

1. Start QEMU with `make qemu-gdb`
2. Connect GDB and load kernel symbols:
   ```bash
   (gdb) target remote :25501
   (gdb) file kernel/kernel
   ```
3. Add user program symbols:
   ```bash
   (gdb) add-symbol-file user/_your_program 0x0
   ```
4. Set breakpoints in user code:
   ```bash
   (gdb) b your_file.c:line_number
   ```
5. Continue execution until your user program runs:
   ```bash
   (gdb) c
   ```

## Common Debugging Scenarios

### Debugging Kernel Panics

When the kernel panics, GDB will stop execution. You can:

1. Check the backtrace to see the call stack:
   ```bash
   (gdb) bt
   ```

2. Examine the registers at the time of panic:
   ```bash
   (gdb) info registers
   ```

3. Look at the assembly around the panic:
   ```bash
   (gdb) x/10i $pc
   ```

### Debugging System Calls

To debug system calls:

1. Set a breakpoint at the system call entry point:
   ```bash
   (gdb) b syscall
   ```

2. Continue until you hit the breakpoint:
   ```bash
   (gdb) c
   ```

3. Step through the system call handling code:
   ```bash
   (gdb) s
   ```

### Debugging Memory Issues

For memory-related bugs:

1. Check page table entries:
   ```bash
   (gdb) print/x *((pte_t*)0x...)
   ```

2. Examine memory contents:
   ```bash
   (gdb) x/16wx 0x80000000  # Examine 16 words in hex
   (gdb) x/32c 0x80001000   # Examine 32 characters
   ```

3. Set watchpoints on memory locations:
   ```bash
   (gdb) watch *0x80000000
   ```

## Troubleshooting

### Common Issues and Solutions

**Problem**: `gdb` connection fails with "Connection refused"
- **Solution**: Make sure QEMU is running with `make qemu-gdb` and the port (usually 25501) is correct

**Problem**: Cannot set breakpoints in user programs
- **Solution**: Make sure you've loaded the user program symbols with `add-symbol-file`

**Problem**: Breakpoints are not hit in user space
- **Solution**: User programs need to be actually executed. Try running the program in QEMU first, then the breakpoint should trigger

**Problem**: GDB shows `??` for function names
- **Solution**: Load the appropriate symbol file (`file kernel/kernel` for kernel code, `add-symbol-file user/_program 0x0` for user code)

**Problem**: `riscv64-elf-gdb` command not found
- **Solution**: Check if the binary is installed and the path is correctly set in your shell configuration

### Alternative Debugging Methods

If GDB is not working or you need quick debugging:

1. **Printf debugging**: Add `printf()` statements in your code
2. **Kernel panic messages**: xv6 will print useful information when panicking
3. **QEMU monitor**: Press `Ctrl+A` then `C` to access QEMU monitor for low-level debugging
4. **Static analysis**: Use tools like `cppcheck` or compiler warnings to catch issues early