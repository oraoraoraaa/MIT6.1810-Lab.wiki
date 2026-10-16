# Preface

This wiki page digs to deeper details of the [`xv6 book`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/util/Reference/book-riscv-rev5.pdf).

The document will try to explore and explain the original `xv6-OS` code in great detail, to fully understand the way `xv6-OS` is running.

# Table of Contents

- [Chapter 1: Operating System Interfaces](#chapter-1-operating-system-interfaces)

  - [File System](#file-system)

- [Chapter 2: Operating System Organization](#chapter-2-operating-system-organization)

  - [Boot Sequence](#boot-sequence)
  - [Systemcall Procedure](#systemcall-procedure)

- [Chapter 3: Page Tables](#chapter-3-page-tables)

  - [Fundamental Concept](#fundamental-concept)
  - [Part of `vm.c` Explanation](#part-of-vmc-explanation)
  - [`kalloc.c` Explanation](#kallocc-explanation)

- [Chapter 4: Traps and System Calls](#chapter-4-traps-and-system-calls)

  - [Fundamental Concept](#fundamental-concept-1)
  - [Registers for Traps](#registers-for-traps)
  - [Trap Handling Procedure](#trap-handling-procedure)
  - [System Calls Arguments](#system-calls-arguments)

- [Chapter 6: Interrupts and device drivers](#chapter-6-interrupts-and-device-drivers)

  - [Printing the Shell Prompt](#printing-the-shell-prompt)

- [Reference](#reference)
  - [RISC-V Base Instruction Format](#risc-v-base-instruction-format)
  - [RISC-V Assembly](#risc-v-assembly)
  - [RISC-V Registers](#risc-v-registers)
  - [RISC-V Stack Frame](#risc-v-stack-frame)
  - [Array of Function Pointers](#array-of-function-pointers)

# Chapter 1: Operating System Interfaces

## File System

> **FILE SYSTEM**
>
> ![fujishirodai](https://github.com/user-attachments/assets/8c82c442-84b8-4275-9271-3a18222a48d3)

`xv6` uses a simple file system with the following components:

- Inodes: Metadata for files and directories.
- Directories: Special files mapping names to inode numbers.
- Blocks: Data storage units.

![WIKIC1inode](https://github.com/user-attachments/assets/6ea70629-98bb-47f8-b67f-5664b2d016f1)

There's a map in each directory that gives the corresponding information of `filename` and `inode number`. When accessing a file using the filename, the system jumps to the inode using this information. The inode stores the block numbers in memory it points to, and use the blocks for saving the actual file.

The structure in more details can be represented with the following graph:

![WIKIC1fileSystem](https://github.com/user-attachments/assets/6cd00003-69f5-4d47-979f-95092847585e)

> The size of a block is defined in `/kernel/fs.h`
>
> ```C
> // On-disk file system format.
> // Both the kernel and user programs use this header file.
>
>
> #define ROOTINO  1   // root i-number
> #define BSIZE 1024  // block size
> /* Existing code ... */
> ```

### Directory is A FILE

In xv6, a directory like `/user/some_path` is just a special file named `some_path`. It contains a list of **directory entries** (`de0`, `de1`, ... in graph).

This is the code of `dirent` in `/kernel/fs.h`:

```C
// Directory is a file containing a sequence of dirent structures.
#define DIRSIZ 14

struct dirent {
  ushort inum;
  char name[DIRSIZ];
};
```

We can see that each `dirent` contains a unsigned short number `inum`, the number of inode, and the name of the file `name[DIRSIZ]`.

This is the map between the file name and the inode number.

> It's possible that multiple file names point to one single inode, and this means that these different file names are underlying the same file.

### Inodes

Files and directories are represented by on-disk data structures called inodes. The kernel keeps a copy of active inodes in memory.

`struct inode` in `/kernel/file.h` is the in-memory representation of an on-disk inode. It contains metadata about a file or directory, but not the file's name.

```C
// in-memory copy of an inode
struct inode {
  uint dev;           // Device number
  uint inum;          // Inode number
  int ref;            // Reference count
  struct sleeplock lock; // protects everything below here
  int valid;          // inode has been read from disk?

  // copy of disk inode
  short type;         // File type
  short major;
  short minor;
  short nlink;        // Number of links to file
  uint size;
  uint addrs[NDIRECT+1]; // Pointers to data blocks
};
```

> On-Disk vs. In-Memory Inodes
>
> It's crucial to understand that there are two different "versions" of an inode:
>
> 1.  **On-Disk Inode (`struct dinode`)**: This is the version that is permanently stored on the hard disk or SSD. Its structure is defined in `/kernel/fs.h`. It contains only the essential, persistent metadata: file type, size, link count, and the addresses of its data blocks. It is compact and contains nothing that is only relevant while the system is running.
>
> ```C
> // On-disk inode structure
> struct dinode {
>   short type;           // File type
>   short major;          // Major device number (T_DEVICE only)
>   short minor;          // Minor device number (T_DEVICE only)
>   short nlink;          // Number of links to inode in file system
>   uint size;            // Size of file (bytes)
>   uint addrs[NDIRECT+1];   // Data block addresses
> };
> ```
>
> 2.  **In-Memory Inode (`struct inode`)**: This is the version the kernel works with in RAM. As you can see from the struct definition above, it contains a full copy of the on-disk inode's fields (`type`, `nlink`, `size`, etc.), but adds extra fields that are needed for managing the inode while it's in use:
>     - `ref` (Reference Count): Counts how many in-memory references point to this inode. The kernel won't discard an inode from memory as long as its reference count is greater than zero.
>     - `lock` (Sleep Lock): A lock to prevent race conditions when multiple processes try to access the same inode simultaneously.
>     - `valid`: A flag indicating whether the in-memory inode's data has been loaded from the disk and is valid.
>
> **Why the separation?**
>
> This design is all about **efficiency**. Disk access is extremely slow compared to memory access. The kernel can't go to the disk every time it needs to read a file's size. Instead, when an inode is first needed, the kernel:
>
> 1.  Reads the `struct dinode` from the disk.
> 2.  Copies its contents into an in-memory `struct inode`.
> 3.  Initializes the memory-only fields (`ref`, `lock`, etc.).
> 4.  Keeps this in-memory copy in a cache (`itable`).
>
> All subsequent operations on the file use this fast, in-memory copy. If the inode is modified (e.g., the file size changes), the kernel updates the in-memory copy and marks it as "dirty." The changes are only written back to the on-disk `dinode` later, either periodically or when the inode is no longer in use. This strategy dramatically reduces disk I/O and improves system performance.

- `uint addrs[NDIRECT + 1]` (`NDIRECT` is 12): This array holds the addresses of the data blocks that contain the file's content.
  - `addrs[0]` to `addrs[11]` are **direct pointers** to data blocks.
  - `addrs[12]` is an **indirect pointer**: it points to a block that itself contains an array of more block addresses.

This design is typical in UNIX-like file systems to balance simplicity with support for large files.

The kernel caches active inodes in an in-memory table called `itable`.

```C
struct {
  struct spinlock lock;
  struct inode inode[NINODE];
} itable;
```

An inode number (`inum`) refers to an inode's position on the disk. To use an inode, the kernel scans the `itable` for an entry with the correct `inum`. If not found, it allocates an entry in the `itable`, reads the inode from the disk, and caches it.

> **Additional Information**
>
> An inode describes a single unnamed file. The inode disk structure holds metadata: the file's type, its size, the number of links referring to it, and the list of blocks holding the file's content.
>
> The inodes are laid out sequentially on disk. Each inode has a unique number (`inum`) that identifies its position on the disk.
>
> The kernel keeps the `itable` as an in-memory cache of active inodes. This provides a single place to synchronize access from multiple processes and avoids repeated disk reads. The in-memory inodes also include bookkeeping information not stored on disk, like the reference count (`ref`).

### File Descriptors

A file descriptor is a small, non-negative integer that a process uses to identify an open file.

Each process has its own private table of open files, which is an array of pointers to `struct file`. This table is the `ofile` field in `struct proc` (`/kernel/proc.h`).

```C
// Per-process state
struct proc {
  // ...
  struct file *ofile[NOFILE];  // Open files
  // ...
};
```

The file descriptor is simply the **index** into this `ofile` array. For example, if a process opens a file and the kernel returns file descriptor `3`, it means that `p->ofile[3]` now points to a `struct file` that represents the open file.

### `struct stat`

`struct stat` (`/kernel/stat.h`) is a user-facing structure that holds file metadata. It's a clean way for the kernel to provide file information without exposing internal kernel structures like `struct inode`.

```C
#define T_DIR     1   // Directory
#define T_FILE    2   // File
#define T_DEVICE  3   // Device

struct stat {
  int dev;     // File system's disk device
  uint ino;    // Inode number
  short type;  // Type of file
  short nlink; // Number of links to file
  uint64 size; // Size of file in bytes
};
```

When a user program calls `fstat(fd, &st)`, the kernel performs these steps:

1.  It uses the file descriptor `fd` to index into the current process's `ofile` table (`p->ofile[fd]`).
2.  This gives it a pointer to the `struct file` for the open file.
3.  The `struct file` contains a pointer to the in-memory `struct inode`.
4.  The kernel reads the metadata from the `struct inode` and copies it into the `struct stat` that the user provided.

In summary, the file descriptor is the key that connects a user's request to the kernel's internal representation of an open file.

# Chapter 2: Operating System Organization

## Boot Sequence

> **BOOT SEQUENCE**
>
> ![40mPalbum](https://github.com/user-attachments/assets/052cf9ab-312a-48f7-8fb2-174c9f8fb9e5)

### ONE: Power on and Load Kernel into Memory

When running

```shell
make qemu
```

we are actually configuring `qemu` for start up procedure in the following commands:

```shell
qemu-system-riscv64 -machine virt -bios none -kernel kernel/kernel -m 128M -smp 3 -nographic -drive file=fs.img,if=none,format=raw,id=x0 -device virtio-blk-device,drive=x0,bus=virtio-mmio-bus.0
```

- `-bios none` tells `qemu` not to use the traditional bios.
- `-kernel kernel/kernel` explicitly tells the `qemu` the location of the kernel file.

The kernel linker file `/kernel/kernel.ld` defines the loading address, i.e. where the first instruction is stored (in physical address).

```
OUTPUT_ARCH( "riscv" )
ENTRY( _entry )

SECTIONS
{
  /*
   * ensure that entry.S / _entry is at 0x80000000,
   * where qemu's -kernel jumps.
   */
  . = 0x80000000;

  .text : {
```

### TWO: Set up Stack for Each CPU (/kernel/entry.S)

Looking at the `/kernel/kernel.asm` file, we can see the contents stored in `0x80000000`:

```asm

kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	00019117          	auipc	sp,0x19
    80000004:	ab010113          	addi	sp,sp,-1360 # 80018ab0 <stack0>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	661040ef          	jal	80004e76 <start>
```

The instructions on the left side is the pseudo instruction to demonstrate what the code is supposed to do, and instructions on the right side is the disassembly and the exact instruction that CPU executes when running.

> Go to [reference for RISC-V instructions](#risc-v-assembly) if you are not familiar with the RISC-V assembly syntax.

1. `la sp, stack0` is being separated into

```asm
auipc	sp,0x19
addi	sp,sp,-1360 # 80018ab0 <stack0>
```

- `auipc sp, 0x19`: `auipc` (Add Upper Immediate to PC) calculates an address relative to the program counter (pc). It sets sp to pc + 0x19000, which is 0x80000000 + 0x19000 = 0x80019000.
- `addi sp, sp, -1360`: This then adjusts sp to the precise address of `stack0`. The final address is `0x80019000 - 1360 = 0x80018ab0`, which the comment confirms is the address of `stack0`.

Note that `stack0` is defined in `/kernel/start.c`:

```C
__attribute__ ((aligned (16))) char stack0[4096 * NCPU];
```

2. `li a0, 1024*4`: This is another pseudo-instruction, `li` (Load Immediate), which loads the value `4096` (the stack size) into register `a0`. The assembler implements this with:

`lui a0, 0x1`: lui (Load Upper Immediate) loads `0x1` into the upper 20 bits of `a0`, making `a0` equal to `0x1000` (which is `4096`).

3. `csrr a1, mhartid`: This instruction reads the value from the `mhartid` control and status register (CSR) into register `a1`. The `mhartid` register holds the ID of the current CPU core.

4. `addi a1, a1, 1`: It adds `1` to the hartid in `a1`. This is because the stack offset calculation is `hartid + 1` (cpu0, cpu1, ...).

5. `mul a0, a0, a1`: This multiplies the stack size in `a0` (4096) by (hartid + 1) in `a1`. The result, which is the total stack offset for the current core, is stored back in `a0`.

6. `add sp, sp, a0`: This adds the calculated offset from `a0` to the base address of `stack0` (currently in sp). This sets the stack pointer to the correct starting position for the current CPU core.

Until now, the program has set a 4kb stack for each CPU, with the stack pointer points to the correct position. The structure of the stack is shown below in the picture.

![WIKIC2stackSetup](https://github.com/user-attachments/assets/889d2b68-5c7b-4945-9cd2-eb8a44091419)

Recall that the stack grows to the lower address. The free space in the stack of a CPU is under the corresponding stack pointer.

### THREE: Switch Processor Mode (/kernel/start.c)

The assembly code of the kernel indicates that the after the entry, the code calls `start`, which is defined in [`/kernel/start.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/util/xv6-OS/kernel/start.c).

1. Set the Return Privilege Mode

```C
/* Existing code ... */

// entry.S jumps here in machine mode on stack0.
void
start()
{
  // set M Previous Privilege mode to Supervisor, for mret.
  unsigned long x = r_mstatus(); /* Read mstatus register */
  x &= ~MSTATUS_MPP_MASK;
  x |= MSTATUS_MPP_S;
  w_mstatus(x);

  /* Existing code ... */
}
```

> The constant definition can be found in [`/kernel/riscv.h`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/util/xv6-OS/kernel/riscv.h):
>
> ```C
> // Machine Status Register, mstatus
>
> #define MSTATUS_MPP_MASK (3L << 11) // previous mode.
> #define MSTATUS_MPP_M (3L << 11)
> #define MSTATUS_MPP_S (1L << 11)
> #define MSTATUS_MPP_U (0L << 11)
> ```

The `mstatus` register holds the processor's current status. The MPP (Machine Previous Privilege) bits in this register tell the CPU which privilege mode to return to after executing an `mret` (machine return) instruction.

This code reads `mstatus`, clears the existing MPP bits, and then sets them to `MSTATUS_MPP_S` (Supervisor mode). This effectively says: "When we execute mret, we want to drop from Machine mode down to Supervisor mode."

2. Set the Return Address

```C
// set M Exception Program Counter to main, for mret.
  // requires gcc -mcmodel=medany
  w_mepc((uint64)main); /* Write mepc register */

```

The `mepc` (Machine Exception Program Counter) register holds the address where execution should resume after an `mret`. This line sets `mepc` to the memory address of the `main()` function.

Now, the `mret` instruction knows where to jump (main) and which mode to enter (Supervisor).

3. Disable Paging

```C
  // disable paging for now.
  w_satp(0);
```

The `satp` (Supervisor Address Translation and Protection) register controls virtual memory (paging). By writing `0` to it, we are disabling paging. This means that for now, all memory addresses used by the kernel are physical addresses, not virtual ones. Paging will be enabled later.

4. Delegate Interrupts and Exceptions

```C
  // delegate all interrupts and exceptions to supervisor mode.
  w_medeleg(0xffff);
  w_mideleg(0xffff);
```

By default, all traps (interrupts and exceptions) are handled in M-mode. This is inefficient for an OS. The kernel in S-mode should handle them.

`medeleg` (Machine Exception Delegation) and `mideleg` (Machine Interrupt Delegation) are registers that control this. Writing `0xffff` requests delegation for the low 16 cause bits that the hardware allows to be delegated. This is not all possible causes: unsupported or non-delegatable bits remain zero, and traps originating in M-mode are not delegated down to S-mode.

> What's Interrupt and Exception? Why is it Inefficient to be Handled in M-Mode?
>
> An **exception** is an unexpected event from within the CPU, e.g., an illegal instruction, a page fault, or a system call from user mode (the `ecall` instruction). An **interrupt** is an external event, e.g., a timer tick or a notification that a disk has finished reading a block.
>
> In RISC-V, the highest privilege level is Machine Mode (M-Mode). It is the most trusted part of the system and has full control over the hardware. When the system boots, it starts in M-Mode. The default behavior is for all traps (interrupts and exceptions) to be handled in M-Mode. This ensures that the machine has a predictable way to respond to critical events from the very beginning.
>
> However, having the OS kernel (which runs in Supervisor Mode, S-Mode) constantly switch back to M-Mode for every single trap is inefficient. The delegation registers (`medeleg` and `mideleg`) allow M-Mode to selectively forward traps to S-Mode, letting the OS handle them directly without the overhead of a privilege level change. This is why xv6 immediately delegates all interrupts and exceptions to S-mode during startup.

5. Enable Supervisor-level Interrupts

```C
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
```

This configures the `sie` (Supervisor Interrupt Enable) register to enable supervisor-level timer interrupts (`SIE_STIE`) and external interrupts (`SIE_SEIE`).

`SIE_STIE` and `SIE_SEIE` are also defined in [`/kernel/riscv.h`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/util/xv6-OS/kernel/riscv.h):

```C
// Supervisor Interrupt Enable
#define SIE_SEIE (1L << 9) // external
#define SIE_STIE (1L << 5) // timer
```

6. Configure Physical Memory Protection (PMP)

```C
  // configure Physical Memory Protection to give supervisor mode
  // access to all of physical memory.
  w_pmpaddr0(0x3fffffffffffffull);
  w_pmpcfg0(0xf);
```

PMP is a hardware feature that can restrict memory access for different privilege modes. This code configures the PMP to give S-mode full and unrestricted access to the entire 58-bit physical address space.

7. Initialize Timer

```C
  // ask for clock interrupts.
  timerinit();
```

This calls the `timerinit()` function to set up the hardware clock to start generating timer interrupts. These are essential for scheduling and multitasking.

> `timerinit()` function handles the one-time setup for the hardware timer on each CPU core.
>
> ```C
> void
> timerinit()
> {
>   // enable supervisor-mode timer interrupts.
>   w_mie(r_mie() | MIE_STIE);
>
>   // enable the sstc extension (i.e. stimecmp).
>   w_menvcfg(r_menvcfg() | (1L << 63));
>
>   // allow supervisor to use stimecmp and time.
>   w_mcounteren(r_mcounteren() | 2);
>
>   // ask for the very first timer interrupt.
>   w_stimecmp(r_time() + 1000000);
> }
> ```
>
> w_mie(...): Enables machine-level timer interrupts (MIE_STIE).
>
> w_menvcfg(...): Enables a specific RISC-V extension (sstc) that allows the supervisor to set its own timer compare value.
> w_mcounteren(...): Explicitly allows S-mode to access the timer registers.
>
> w_stimecmp(...): This is the key part. It sets a "deadline" for the timer.
>
> r_time() reads the current time, and we add a small offset (1,000,000 ticks). When the hardware clock's value reaches this deadline, it will trigger the first timer interrupt. This interrupt will be handled in S-mode, allowing the kernel to perform tasks like process scheduling.

8. Store Hart (CPU) ID

```C
  // keep each CPU's hartid in its tp register, for cpuid().
  int id = r_mhartid();
  w_tp(id);
```

`r_mhartid()` reads the unique ID of the current CPU core (hart).

This ID is then stored in the `tp` (thread pointer) register. This is a clever trick: the `tp` register is private to each core, so kernel code can later read this register to quickly find out which CPU it is running on.

9. Switch to Supervisor Mode

```C
  // switch to supervisor mode and jump to main().
  asm volatile("mret");
```

This is the final, critical step. The `mret` instruction does the following automatically:

1. Sets the privilege level to the value stored in mstatus.MPP (which we set to Supervisor).
2. Jumps to the address stored in mepc (which we set to main).

After this instruction, the CPU is no longer in M-mode. It is now in S-mode and has begun executing the `main()` function.

### FOUR: Initialize Per CPU (/kernel/main.c)

After `start()` prepares the machine and switches to Supervisor mode, all CPU cores jump to `main()`.

The `main()` function is the heart of the xv6 kernel initialization. However, they behave differently based on their ID. The logic is split to ensure that global kernel systems are initialized only once, while per-CPU systems are initialized on every core. This is managed by checking `cpuid()`, which returns the current core's ID.

> The following code is from [`/kernel/main.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/util/xv6-OS/kernel/main.c).

A `volatile static int started = 0`; flag is used to coordinate this process.

```C
#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "defs.h"

volatile static int started = 0;

```

The first CPU core (with ID 0) is special. It has the critical job of initializing all the shared, global parts of the kernel before any other core can proceed.

First, it sets up the console and printf so it can print status messages.

```C
  if(cpuid() == 0){
    consoleinit();
    printfinit();
    printf("\n");
    printf("xv6 kernel is booting\n");
    printf("\n");
```

Then, it performs a sequence of critical initializations:

```C
    kinit();         // physical page allocator
    kvminit();       // create kernel page table
    kvminithart();   // turn on paging
    procinit();      // process table
    trapinit();      // trap vectors
    trapinithart();  // install kernel trap vector
    plicinit();      // set up interrupt controller
    plicinithart();  // ask PLIC for device interrupts
    binit();         // buffer cache
    iinit();         // inode table
    fileinit();      // file table
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
```

- `kinit()`: Initializes the physical page allocator. This system manages the computer's physical RAM, keeping track of which pages are free and which are in use.
- `kvminit()`: Creates the kernel's page table. This sets up the virtual memory layout for the kernel, mapping virtual addresses to physical addresses. However, it does not turn on paging yet.
- `kvminithart()`: This is a per-hart (per-CPU) function that enables paging. It loads the address of the newly created kernel page table into the `satp` register. From this point on, the boot CPU is using virtual memory.
- `procinit()`: Initializes locks, states, and kernel-stack virtual addresses in the statically allocated `struct proc proc[NPROC]` array. The array itself is not allocated by this function.
- `trapinit()` and `trapinithart()`: These set up the trap handling mechanism. Traps include system calls, illegal instructions, and device interrupts. `trapinit` does global setup, and `trapinithart` installs the kernel's trap handler for this specific CPU by writing its address to the `stvec` register.

- `plicinit()` and `plicinithart()`: These initialize the Platform-Level Interrupt Controller (PLIC). The PLIC is responsible for routing interrupts from external devices (like the disk) to the CPU cores. `plicinit` sets up the PLIC itself, and `plicinithart` enables this specific CPU to receive those interrupts.
- `binit()`, `iinit()`, `fileinit()`: These initialize the file system layers: the buffer cache (for disk blocks), the inode table, and the open file table.
- `virtio_disk_init()`: Initializes the driver for the emulated hard disk, making it ready for read/write operations.
- `userinit()`: Creates the very first user-space process. This function sets up a process that will run a small program (usually `/init` or `/sh`), which is responsible for starting the user-level shell and other programs. This is the moment the kernel transitions from being a standalone program to a host for user processes.
- `__sync_synchronize(); started = 1;`: Finally, after all global systems are ready, the boot CPU sets the started flag to 1. The `__sync_synchronize()` is a memory barrier that orders prior initialization writes before publishing `started = 1`; the waiting CPUs also use a barrier after observing the flag. It does not promise immediate visibility.

All other CPU cores (ID > 0) also start in `main()`, but they enter the else block. Their job is much simpler.

These cores immediately hit a `while` loop, where they "spin," waiting for the started flag to become 1. This ensures they don't start their own setup until the boot CPU has finished the main initialization.

Once started is 1, they proceed with their own per-CPU initialization:

```C
  } else {
    while(started == 0)
      ;
    __sync_synchronize();
    printf("hart %d starting\n", cpuid());
    kvminithart();    // turn on paging
    trapinithart();   // install kernel trap vector
    plicinithart();   // ask PLIC for device interrupts
  }
```

- `kvminithart()`: Each core must enable paging for itself by loading the kernel page table into its own satp register.
- `trapinithart()`: Each core must install the trap handler for itself by setting its own `stvec` register.
- `plicinithart()`: Each core must tell the PLIC that it is ready to handle device interrupts.

After its initialization is complete (whether it's the boot CPU or another core), every CPU calls the `scheduler()` function. The scheduler's job is to find a runnable process and start executing it. Since no CPU ever returns from the scheduler, this is the final step of the boot process. The kernel is now fully running, managing processes, and ready to handle interrupts and system calls.

```C
  scheduler();
}
```

### FIVE: Create First Process (/kernel/proc.c - userinit())

The `userinit` function is called by the boot CPU (`hart 0`) to create the very first user-space process.

```C
// Set up first user process.
void
userinit(void)
{
  struct proc *p;

  p = allocproc();
  initproc = p;

  p->cwd = namei("/");

  p->state = RUNNABLE;

  release(&p->lock);
}

```

The `userinit()` here is minimum and requires the conjunction with `forkret` to properly start the new process.

- `allocproc()`: This function allocates a new process structure. Critically, it sets the new process's initial instruction pointer (`ra` in the context) to the `forkret` function. This means when the scheduler runs this process for the first time, it will start executing `forkret`.

> We would skip some details and really low-level code right now, because we currently do not have enough knowledge to understand it.

- `initproc = p`: It designates this first process as `initproc`.
- `p->state = RUNNABLE`: It marks the process as ready to be run by the scheduler.

At this point, the first process has been created, but it has no user memory and is set to start executing in the kernel at `forkret`.

When the scheduler first runs `initproc`, execution begins at `forkret`. This function has special logic for the very first time it's run.

```C
// ...existing code...
void
forkret(void)
{
// ...existing code...
  static int first = 1;
  struct proc *p = myproc();

  // Still holding p->lock from scheduler.
  release(&p->lock);

  if (first) {
// ...existing code...
    fsinit(ROOTDEV);

    first = 0;
// ...existing code...
    __sync_synchronize();

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    if (p->trapframe->a0 == -1) {
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
// ...existing code...
}
// ...existing code...
```

- `if (first)`: A static variable first ensures this block only runs once for the entire system.
- `fsinit(ROOTDEV)`: It initializes the file system. This must be done from a process context (not main) because it might need to sleep.
- `kexec("/init", ...)`: This is the key step. `kexec` is a special version of the exec system call. It loads the `/init` user program from the file system into the memory of the current process (`initproc`). It sets up the user page table, stack, and instruction pointer to run `/init`.
- Return to User Space: After `kexec` prepares the process, `forkret` continues and executes code to transition the CPU from kernel mode to user mode, starting execution at the beginning of the `/init` program.

### SIX: Starting up the Shell (/user/init.c)

The `/init` program (from [`user/init.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/util/xv6-OS/user/init.c)) is now running. Its job is to set up the console and repeatedly start a shell.

```C
// ...
int main(void)
{
  // ... setup console file descriptors ...

  for(;;){
    printf("init: starting sh\n");
    pid = fork(); // Create a child process
    // ...
    if(pid == 0){
      exec("sh", argv); // The child process becomes the shell
      // ...
    }
    // ...
    wait((int *) 0); // The parent (init) waits for the shell to exit
  }
}
```

Now the system has successfully booted, and the `shell` is running as the child process of the `init`, while commands that are inputted into the `shell` will start another child process of `shell` to run.

## Systemcall Procedure

> **SYSTEMCALL PRODEDURE**
>
> ![nekomiku](https://github.com/user-attachments/assets/6704ec4f-5eee-405e-b62b-a154f1a5f16d)
>
> A more detailed system call procedure explanation focusing on trampoline and traps is down in [Chapter 4 - Traps and Trampoline]()

When invoking a systemcall from userspace, the OS must switch from user space to kernel space, and then change the CPU mode from the user mode to supervisor (kernel) mode to execute some privilege instructions.

The general steps can be demonstrated by the following graph.

![WIKIC2systemcallProcedure](https://github.com/user-attachments/assets/8c2cf07f-ecb0-4357-8fd5-50abc3040b2c)

We will dig into the source code of each step and see in detail how does it work.

> The example code we used below are from the practice problem of Chapter 2 in the xv6 book:
>
> "Add a system call to xv6 that returns the amount of free memory available."
>
> The detailed implemention method is documented after explaining the general steps.

### ONE: User Program Calls a Library Function

In userspace, a function `freemem()` is called.

```C
/* Example code */
int free = freemem();
```

> We can call this function because it is declared in `user.h`:
>
> ```C
> // system calls
> int fork (void);
> int exit (int) __attribute__ ((noreturn));
> /* Existing code ... */
> int uptime (void);
> int freemem (void); /* freemem() declared */
> ```

and implemented as a system call stub.

### TWO: System Call Stub (Assembly Wrapper)

When compiling the system, the `Makefile` invokes the perl script `user/usys.pl`, which produces `user/usys.S`, the actual system call stubs, which use the RISC-V ecall instruction to transition to the kernel.

Therefore, the actual code for `freemem()` is generated by `usys.pl` as an assembly stub in `usys.S`. :

```asm
.global freemem
freemem:
    li a7, SYS_freemem   # Load system call number into register a7
    ecall                # Trigger a system call (trap to kernel)
    ret                  # Return to user code
```

We can see that the stub loads the immediate value `SYS_freemem` into register `a7`. The system call numbers like `SYS_freemem` are defined in `kernel/syscall.h`:

```C
// System call numbers
#define SYS_fork 1
#define SYS_exit 2
#define SYS_wait 3
/* Existing code ... */
#define SYS_close 21
#define SYS_freemem 22  /* SYS_freemem defined here */
```

> `usys.pl` will generate the assembly file `usys.S` using the following configuration for each `entry`.
>
> ```C
> #!/usr/bin/perl -w
>
> # Generate usys.S, the stubs for syscalls.
>
> print "# generated by usys.pl - do not edit\n";
>
> print "#include \"kernel/syscall.h\"\n";
>
> sub entry {
>     my $prefix = "sys_";
>     my $name = shift;
>     if ($name eq "sbrk") {
> 	print ".global $prefix$name\n";
> 	print "$prefix$name:\n";
>     } else {
> 	print ".global $name\n";
> 	print "$name:\n";
>     }
>     print " li a7, SYS_${name}\n";
>     print " ecall\n";
>     print " ret\n";
> }
>
> entry("fork");
> entry("exit");
> /* Existing code ... */
> entry("uptime");
> entry("freemem"); /* freemem added here */
> ```

### THREE: Trap to Kernel (Context Switch)

When `ecall` is executed, the CPU switches from user mode to supervisor (kernel) mode. This is where the **trampoline** and **trapframe** come into play.

> **Trampoline and Trapframe**
>
> The **trampoline** is a special page of assembly code that serves as a bridge between user space and kernel space. It's located in `kernel/trampoline.S` and holds the following characteristics:
>
> 1. **Same Virtual Address Everywhere**: The trampoline is mapped at virtual address `TRAMPOLINE (0x3FFFFFF000)` in both every user process's page table and the kernel's page table. When transitioning from user to kernel mode, we need to switch page tables. The trampoline must be accessible at the same virtual address in both page tables so execution can continue seamlessly during the switch.
>
> 2. **Contains Two Main Functions**:
>    - `uservec`: User → Kernel transition
>    - `userret`: Kernel → User transition
>
> Its memory layout is defined in `kernel/memlayout.h`:
>
> ```C
> // map the trampoline page to the highest address,
> // in both user and kernel space.
> #define TRAMPOLINE (MAXVA - PGSIZE)
>
> // TRAPFRAME is one page below the trampoline
> #define TRAPFRAME (TRAMPOLINE - PGSIZE)
> ```
>
> The **trapframe** is a data structure that stores the complete state of a user process when it traps into the kernel. The structure is defined in `kernel/proc.h`:
>
> ```C
> // per-process data for the trap handling code in trampoline.S.
> // sits in a page by itself just under the trampoline page in the
> // user page table. not specially mapped in the kernel page table.
> struct trapframe {
>   /*   0 */ uint64 kernel_satp;   // kernel page table
>   /*   8 */ uint64 kernel_sp;     // top of process's kernel stack
>   /*  16 */ uint64 kernel_trap;   // usertrap()
>   /*  24 */ uint64 epc;           // saved user program counter
>   /*  32 */ uint64 kernel_hartid; // saved kernel tp
>   /*  40 */ uint64 ra;
>   /*  48 */ uint64 sp;
>   /*  56 */ uint64 gp;
>   /*  64 */ uint64 tp;
>   /*  72 */ uint64 t0;
>   /*  80 */ uint64 t1;
>   /*  88 */ uint64 t2;
>   /*  96 */ uint64 s0;
>   /* 104 */ uint64 s1;
>   /* 112 */ uint64 a0;            // System call return value goes here
>   /* 120 */ uint64 a1;
>   /* 128 */ uint64 a2;
>   /* 136 */ uint64 a3;
>   /* 144 */ uint64 a4;
>   /* 152 */ uint64 a5;
>   /* 160 */ uint64 a6;
>   /* 168 */ uint64 a7;            // System call number
>   /* 176 */ uint64 s2;
>   /* 184 */ uint64 s3;
>   /* 192 */ uint64 s4;
>   /* 200 */ uint64 s5;
>   /* 208 */ uint64 s6;
>   /* 216 */ uint64 s7;
>   /* 224 */ uint64 s8;
>   /* 232 */ uint64 s9;
>   /* 240 */ uint64 s10;
>   /* 248 */ uint64 s11;
>   /* 256 */ uint64 t3;
>   /* 264 */ uint64 t4;
>   /* 272 */ uint64 t5;
>   /* 280 */ uint64 t6;
> };
> ```
>
> Trapframe has the following characteristics:
>
> - Each process has its own trapframe (different physical page for each process)
> - Located at virtual address `TRAPFRAME (0x3FFFFFE000)` in every process
> - Stores all 32 RISC-V registers plus kernel context information
> - Permissions: `RW--` (kernel can read/write, user cannot access)

**The Transition: User → Kernel (`uservec`)**

When `ecall` is executed, the CPU automatically jumps to the address stored in the `stvec` register, which points to `uservec` in `kernel/trampoline.S`:

```asm
.globl uservec
uservec:
    # At this point:
    # - CPU is in supervisor mode
    # - Still using user page table!
    # - Need to save all registers without clobbering them

    # Step 1: Save user a0 in sscratch (special register)
    csrw sscratch, a0

    # Step 2: Load trapframe address into a0
    # TRAPFRAME is at the same virtual address for all processes
    li a0, TRAPFRAME

    # Step 3: Save ALL user registers to trapframe
    sd ra, 40(a0)
    sd sp, 48(a0)
    sd gp, 56(a0)
    # ... (saves all 32 registers)
    sd a7, 168(a0)    # This contains the system call number!
    # ... (more registers)

    # Step 4: Restore original a0 from sscratch and save it
    csrr t0, sscratch
    sd t0, 112(a0)

    # Step 5: Load kernel context from trapframe
    ld sp, 8(a0)      # Switch to kernel stack
    ld tp, 32(a0)     # Load kernel hartid
    ld t0, 16(a0)     # Load usertrap() address
    ld t1, 0(a0)      # Load kernel page table (satp)

    # Step 6: Switch to kernel page table
    sfence.vma zero, zero  # Flush TLB
    csrw satp, t1          # Install kernel page table
    sfence.vma zero, zero  # Flush TLB again

    # Step 7: Jump to usertrap() in kernel
    jalr t0
```

**The Kernel Handler (usertrap)**

After `uservec` completes, execution jumps to `usertrap()` in `kernel/trap.c`:

```C
uint64
usertrap(void)
{
  int which_dev = 0;

  // Verify we came from user mode
  if((r_sstatus() & SSTATUS_SPP) != 0)
    panic("usertrap: not from user mode");

  // Point stvec to kernelvec for handling traps while in kernel
  w_stvec((uint64)kernelvec);

  struct proc *p = myproc();

  // Save user program counter (where to return to)
  p->trapframe->epc = r_sepc();

  if(r_scause() == 8){
    // System call detected!

    if(killed(p))
      kexit(-1);

    // Move past the ecall instruction (4 bytes)
    p->trapframe->epc += 4;

    // Enable interrupts
    intr_on();

    // Call the system call dispatcher
    syscall();
  }
  // ... handle other trap causes ...

  // Return user page table satp value
  uint64 satp = MAKE_SATP(p->pagetable);
  return satp;
}
```

### FOUR: System Call Dispatcher

As detailed in the trampoline section above, `usertrap()` handles various types of traps (system calls, interrupts, exceptions). For system calls specifically, it calls the `syscall()` dispatcher function.

The `syscall()` function in `syscall.c` acts as a dispatcher:

```C
void
syscall (void)
{
  int num;
  struct proc *p = myproc ();

  num = p->trapframe->a7;
  if (num > 0 && num < NELEM (syscalls) && syscalls[num])
    {
      // Use num to lookup the system call function for num, call it,
      // and store its return value in p->trapframe->a0
      p->trapframe->a0 = syscalls[num]();
    }
  else
    {
      printf ("%d %s: unknown sys call %d\n", p->pid, p->name, num);
      p->trapframe->a0 = -1;
    }
}
```

The system call number is read from `trapframe->a7` (saved from register `a7`). The dispatcher uses this number to index into the `syscalls[]` array and invoke the corresponding kernel function.

The `syscalls[]` array in `syscall.c` maps system call numbers to their handler functions:

```C
// An array mapping syscall numbers from syscall.h
// to the function that handles the system call.
static uint64 (*syscalls[]) (void) = {
  [SYS_fork] sys_fork,       [SYS_exit] sys_exit,     [SYS_wait] sys_wait,
  [SYS_pipe] sys_pipe,       [SYS_read] sys_read,     [SYS_kill] sys_kill,
  [SYS_exec] sys_exec,       [SYS_fstat] sys_fstat,   [SYS_chdir] sys_chdir,
  [SYS_dup] sys_dup,         [SYS_getpid] sys_getpid, [SYS_sbrk] sys_sbrk,
  [SYS_pause] sys_pause,     [SYS_uptime] sys_uptime, [SYS_open] sys_open,
  [SYS_write] sys_write,     [SYS_mknod] sys_mknod,   [SYS_unlink] sys_unlink,
  [SYS_link] sys_link,       [SYS_mkdir] sys_mkdir,   [SYS_close] sys_close,
  [SYS_freemem] sys_freemem,    /* sys_freemem added here */
};
```

> This is an array of function pointers. If you are not familiar with this, see [reference](#referenceArrayOfFunctionPointers).

Note that `SYS_freemem` is a constant defined in `syscall.h`, and `sys_freemem` is the actual kernel function to be executed.

### FIVE: Kernel Function Executes

The kernel function (`sys_freemem` in `sysproc.c`) executes:

```C
uint64
sys_freemem (void)
{
  return freemem ();
}
```

This function performs the privileged operation (e.g., calls `freemem()` in `kalloc.c` to count free memory). The result is returned and stored in `p->trapframe->a0`.

### SIX: Return to User Space

As detailed in the trampoline section, the kernel returns to user space via `userret` in the trampoline, which:

1. Switches back to the user page table
2. Restores all user registers from the trapframe (including the return value in `a0`)
3. Returns to user mode via `sret`

```asm
.globl userret
userret:
    # a0 contains user page table satp value

    # Step 1: Switch to user page table
    sfence.vma zero, zero
    csrw satp, a0
    sfence.vma zero, zero

    # Step 2: Load trapframe address
    li a0, TRAPFRAME

    # Step 3: Restore all user registers from trapframe
    ld ra, 40(a0)
    ld sp, 48(a0)
    # ... (restores all registers)
    ld a7, 168(a0)
    # ... (more registers)

    # Step 4: Restore user a0 last
    ld a0, 112(a0)

    # Step 5: Return to user mode
    # sret: returns to user mode and jumps to address in sepc
    sret
```

**Note**: The system call's return value is stored in `p->trapframe->a0` by the kernel, which gets restored into register `a0` for the user program to receive.

### Summary: Complete System Call Flow

```
User Program (freemem())
   ↓ (ecall with a7=SYS_freemem)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TRAMPOLINE: uservec
   • Save all registers → TRAPFRAME
   • Load kernel stack, kernel satp
   • Switch to kernel page table
   • Jump to usertrap()
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
KERNEL: usertrap()
   • Save PC to trapframe->epc
   • Check if system call (scause == 8)
   • Call syscall()
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
KERNEL: syscall()
   • Read syscall# from trapframe->a7
   • Call syscalls[num]()
   • Store return value in trapframe->a0
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
KERNEL: usertrap() returns
   • Return user satp
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TRAMPOLINE: userret
   • Switch to user page table
   • Restore all registers ← TRAPFRAME
   • sret (return to user mode)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
User Program (receives return value in a0)
```

### Example: Solution to Practice Problem

The practice problem in Chapter 2 of xv6 book is:

> "Add a system call to xv6 that returns the amount of free memory available."

As you may aware of, we should design the whole procedure in reversed order, that is, to implement the system call from its last step to the first step. It's always easier to implement a function when the core has been working.

1. Implement the actual core code that will be run to achieve what we want.

Since we hope to get the free memory, we should find somewhere in the kernel that does the memory management. That is, `/kernel/kalloc.c`:

```C
uint64
freemem (void)
{
  uint64 count = 0;
  struct run *r;
  acquire (&kmem.lock);
  r = kmem.freelist;

  while (r)
    {
      count += PGSIZE;
      r = r->next;
    }
  release (&kmem.lock);
  return count;
}
```

This function, `freemem`, is the core implementation for calculating the total amount of free physical memory available to the kernel. It works by iterating through a linked list of free memory pages.

- **`struct run *r;`**: Declares a pointer `r` which will be used to traverse the list of free pages. Each node in the list is a `struct run`.
- **`acquire(&kmem.lock);`**: Before accessing the shared free list (`kmem.freelist`), it acquires a lock. This is crucial in a multi-core system to prevent race conditions where multiple CPUs might try to allocate or free memory at the same time.
- **`r = kmem.freelist;`**: It initializes `r` to point to the head of the free list. `kmem.freelist` is the starting point of the linked list of all available memory pages.
- **`while (r)`**: It loops as long as `r` is not null, meaning there are still free pages in the list to count.
- **`count += PGSIZE;`**: For each free page (`run`) it encounters, it adds `PGSIZE` (the size of a single page, typically 4096 bytes) to the total `count`.
- **`r = r->next;`**: It moves to the next page in the linked list.
- **`release(&kmem.lock);`**: After it has finished traversing the list, it releases the lock, allowing other parts of the kernel to access the memory allocator again.
- **`return count;`**: Finally, it returns the total calculated free memory in bytes.

2. Since the system call dispatcher (`syscall()` in `/kernel/syscall.c`) would index into `[SYS_freemem] sys_freemem` to run `sys_freemem` in `sysproc.c`, we should:

First, add `SYS_freemem` in `/kernel/syscall.h`:

```C
// System call numbers
#define SYS_fork 1
#define SYS_exit 2
/* Existing code ... */
#define SYS_close 21
#define SYS_freemem 22  /* Add here */
```

Second, implement `sys_freemem` in `sysproc.c`:

```C
uint64
sys_freemem (void)
{
  return freemem ();
}
```

Also, we should let `freemem()` in `kalloc.c` can be found from `sysproc.c`. Looking at the header file `/kernel/defs.h`, we can add the line in the corresponding region:

```C
// kalloc.c
void *kalloc (void);
void kfree (void *);
void kinit (void);
uint64 freemem (void);  /* freemem() added here */
```

3. Now the kernel side has been all set. We should configure the `stub` (that is, `usys.pl`) to let user program has the proper `entry` to switch to kernel mode.

```perl
#!/usr/bin/perl -w

# Generate usys.S, the stubs for syscalls.

print "# generated by usys.pl - do not edit\n";

print "#include \"kernel/syscall.h\"\n";

sub entry {
    my $prefix = "sys_";
    my $name = shift;
    if ($name eq "sbrk") {
	print ".global $prefix$name\n";
	print "$prefix$name:\n";
    } else {
	print ".global $name\n";
	print "$name:\n";
    }
    print " li a7, SYS_${name}\n";
    print " ecall\n";
    print " ret\n";
}

entry("fork");
entry("exit");
entry("wait");
entry("pipe");
entry("read");
entry("write");
entry("close");
entry("kill");
entry("exec");
entry("open");
entry("mknod");
entry("unlink");
entry("fstat");
entry("link");
entry("mkdir");
entry("chdir");
entry("dup");
entry("getpid");
entry("sbrk");
entry("pause");
entry("uptime");
entry("freemem");   # entry for freemem added here
```

> **Which language is it?**
>
> Perl is a high-level, interpreted programming language known for its powerful text processing capabilities. It was originally developed for report processing but has grown to support a wide range of tasks, including system administration, web development, and automation.
>
> Key features of Perl:
>
> - Excellent for regular expressions and string manipulation
> - Dynamic typing and automatic memory management
> - Supports procedural, object-oriented, and functional programming styles
> - Widely used for scripting, especially in Unix environments
> - Perl scripts typically have the .pl extension and are executed using the perl interpreter.

4. Finally, we should also let this system call accessible from user programs. Looking at `/user/user.h`, we can see the system calls declared here:

```C
// system calls
int fork (void);
int exit (int) __attribute__ ((noreturn));
int wait (int *);
int pipe (int *);
int write (int, const void *, int);
int read (int, void *, int);
int close (int);
int kill (int);
int exec (const char *, char **);
int open (const char *, int);
int mknod (const char *, short, short);
int unlink (const char *);
int fstat (int fd, struct stat *);
int link (const char *, const char *);
int mkdir (const char *);
int chdir (const char *);
int dup (int);
int getpid (void);
char *sys_sbrk (int, int);
int pause (int);
int uptime (void);
int freemem (void); /* Add freemem() here */
```

Till here, all the procedures have been configured properly.

5. Let's write some test code to test this function.

In `/user` folder, we created a file named `/user/freememtest.c`:

```C
#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int
main (int argc, char *argv[])
{
  int free_mem = freemem ();
  printf ("Free memory: %d bytes\n", free_mem);
  printf ("Free memory: %d KB\n", free_mem / 1024);
  printf ("Free memory: %d pages\n", free_mem / 4096);
}
```

Don't forget to add this to `Makefile` to include it in the compilation.

### Result: Solution to Practice Problem

![WIKIC2systemcallProcedureResult](https://github.com/user-attachments/assets/ab2b36a9-6aa2-4040-aa3e-96c5f97ae163)

## Address Space

Each process has its own virtual address space:

```
0xFFFFFFFFFFFFFFFF ┌──────────────────────────────────────┐
                   │      [Invalid - Unused]              │
                   │                                      │
0x0000004000000000 ├──────────────────────────────────────┤ ← MAXVA (256 GB)
  (256 GB)         │                                      │
                   │      [Invalid - Unused]              │
                   │                                      │
0x0000003FFFFFF000 ├──────────────────────────────────────┤ ← TRAMPOLINE
                   │  Trampoline Code (1 page, 4KB)       │
                   │  Permissions: R-X (kernel only)      │
                   │  [Same physical page as kernel]      │
0x0000003FFFFFE000 ├──────────────────────────────────────┤ ← TRAPFRAME
                   │  Trapframe (1 page, 4KB)             │
                   │  Permissions: RW- (kernel only)      │
                   │  [Stores user registers]             │
0x0000003FFFFFD000 ├──────────────────────────────────────┤ ← USYSCALL (optional)
                   │  Usyscall (1 page, 4KB)              │
                   │  Permissions: R-- (user read-only)   │
                   │  [Stores PID for fast access]        │
                   ├──────────────────────────────────────┤
                   │                                      │
                   │      [Unused - Unmapped]             │
                   │                                      │
                   ├──────────────────────────────────────┤
                   │         Heap (grows ↑)               │
                   │  malloc(), sbrk() allocations        │
                   │  Permissions: RWX-U                  │
                   ├──────────────────────────────────────┤
                   │      [Unused - Unmapped]             │
                   ├──────────────────────────────────────┤
0x0000000000004000 │  User Stack (grows ↓)                │
                   │  Permissions: RWX-U                  │
0x0000000000003000 ├──────────────────────────────────────┤
                   │  Guard Page (1 page)                 │
                   │  Permissions: RW- (not accessible)   │
0x0000000000002000 ├──────────────────────────────────────┤
                   │  Data Segment (global vars)          │
                   │  Permissions: RWX-U                  │
0x0000000000001000 ├──────────────────────────────────────┤
                   │  Text Segment (code)                 │
0x0000000000000000 │  Permissions: R-X-U                  │
                   └──────────────────────────────────────┘
```

All processes share one kernel virtual address space:

![WIKIC2KernelAddressSpace](https://github.com/user-attachments/assets/e9a7d89b-bce0-4cd9-ba5f-8dee80f874e4)

Each process has a kernel stack in the high memory of kernel virtual address space (kstack0, kstack1, etc.). Recall that in the boot sequence, `main.c` calls `kvminit()` to initialize kernel virtual address mapping:

```C
// main.c

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
  if(cpuid() == 0){
    consoleinit();
    printfinit();
    printf("\n");
    printf("xv6 kernel is booting\n");
    printf("\n");
    kinit();         // physical page allocator
    kvminit();       // create kernel page table
    kvminithart();   // turn on paging
    procinit();      // process table
    trapinit();      // trap vectors
    trapinithart();  // install kernel trap vector
    plicinit();      // set up interrupt controller
    plicinithart();  // ask PLIC for device interrupts
    binit();         // buffer cache
    iinit();         // inode table
    fileinit();      // file table
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
      ;
    __sync_synchronize();
    printf("hart %d starting\n", cpuid());
    kvminithart();    // turn on paging
    trapinithart();   // install kernel trap vector
    plicinithart();   // ask PLIC for device interrupts
  }

  scheduler();
}
```

`kvminit()` then jumps to `kvmmake()` to set up kernel page table, and jumps to `proc_mapstacks()` to map a kernel stack for EACH process:

```C
// vm.c

// Initialize the kernel_pagetable, shared by all CPUs.
void
kvminit(void)
{
  kernel_pagetable = kvmmake();
}

// Make a direct-map page table for the kernel.
pagetable_t
kvmmake(void)
{
  pagetable_t kpgtbl;

  kpgtbl = (pagetable_t) kalloc();
  memset(kpgtbl, 0, PGSIZE);

  // uart registers
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);

  // virtio mmio disk interface
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);

  // PLIC
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);

  // map kernel text executable and read-only.
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);

  // map kernel data and the physical RAM we'll make use of.
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);

  // map the trampoline for trap entry/exit to
  // the highest virtual address in the kernel.
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);

  // allocate and map a kernel stack for each process.
  proc_mapstacks(kpgtbl);

  return kpgtbl;
}
```

`proc_mapstacks()` allocates physical pages and maps them to virtual addresses in the kernel page table:

```C
// param.h

#define NPROC        64  // maximum number of processes

// memlayout.h

// map kernel stacks beneath the trampoline,
// each surrounded by invalid guard pages.
#define KSTACK(p) (TRAMPOLINE - ((p)+1)* 2*PGSIZE)

// proc.c

// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
  }
}
```

# Chapter 3: Page Tables

## Fundamental Concept

> **FUNDAMENTAL CONCEPT**
>
> ![luroufan](https://github.com/user-attachments/assets/10a3d60b-3ec7-4fbf-96fb-1c91fe9a8e8f)

The following image explains the relations between all fundamental ideas.

![WIKIC3physicalMemory](https://github.com/user-attachments/assets/97244354-58b4-4987-9463-cc691a36f179)

### Physical Memory (RAM)

The physical memory is the actual place where data are stored in computer. Each **byte** in the memory has an address.

### Page

A page is a fixed-size block of contiguous physical memory. The size is defined by the hardware architecture; on RISC-V, which xv6 uses, the standard page size is `4,096 bytes` (4 KiB).

xv6 works with a 56-bit physical address space, where an address is composed of a 44-bit physical page number (PPN) and a 12-bit offset. The PPN identifies a specific page, and the offset points to an exact byte within that page. Note that `2^12 = 4096`, matching the page size.

### Virtual Memory

Virtual memory is a technique that allows programs to use memory addresses independently of the actual physical memory in the computer. Each program sees its own private address space, which the operating system and hardware map to the real physical RAM.

The Memory Management Unit (MMU) is a hardware component in the CPU that translates these virtual addresses used by programs into physical addresses in RAM. When a program accesses memory, the MMU uses page tables to look up the corresponding physical address, enabling features like isolation, protection, and efficient use of memory.

> **SV39**
>
> Sv39 is a virtual memory address translation scheme defined by the RISC-V architecture for 64-bit systems. The “Sv” stands for “Supervisor Virtual,” and “39” refers to the number of bits in the virtual address supported by this scheme.
>
> - Virtual Address Width: 39 bits (out of 64; upper bits must be sign-extended).
> - Physical Address Width: Typically up to 56 bits, but actual hardware implementations may support less.
> - Page Size: 4 KiB (4096 bytes).
> - Three-Level Page Table: Translation is performed using a three-level page table hierarchy (root, middle, leaf), supporting efficient mapping and large address spaces.

### Page Table

Page table stores the mapping between virtual addresses (used by programs) and physical addresses (locations in RAM). Each mapping is called an **entry**. The amount of entries in one page table is determined by the operating system design.

Each entry in the page table consists of two parts:

1. Physical Page Number (PPN)
2. Flags

The physical page number will points to a page in the physical memory.

The flag includes information about permissions (such as readable, writable, executable) and whether the page is present in memory.

### `satp`

`satp` (Supervisor Address Translation and Protection) register is a special CPU register in RISC-V processors. It controls virtual memory by holding the physical address of the root page table for the current address space, along with mode and address space identifier bits. When the CPU accesses memory, it uses the `satp` register to find the page tables needed to translate virtual addresses into physical addresses.

### Virtual Memory Translation

The overview of the translating process from virtual memory to physical memory is shown as the figure below:

![WIKIC3vaTranslation](https://github.com/user-attachments/assets/f05fa425-b2f1-4885-a49f-b3af08cdff31)

### Translation Lookaside Buffer (TLB)

The Translation Lookaside Buffer (TLB) is a small, fast cache in the CPU that stores recent translations from virtual addresses to physical addresses. When a program accesses memory, the CPU first checks the TLB for the address translation. If the translation is found (a "TLB hit"), memory access is fast. If not (a "TLB miss"), the CPU must look up the translation in the page table, which is slower. The TLB helps speed up virtual memory address translation by avoiding frequent page table lookups.

## Part of `vm.c` Explanation

> **PART OF VM.C EXPLANAION**
>
> ![countryside_taxi](https://github.com/user-attachments/assets/66866eb7-0b25-45ca-9e1d-5fa774adb9ae)

`vm.c` contains functions that implement virtual memory routines, including kernel page table creation, user page table management, mapping/unmapping pages, copying between user/kernel, lazy allocation (vmfault), and freeing page tables. It assumes Sv39 3‑level RISC‑V page tables (levels 2,1,0 with 9-bit indices each).

We will look into the code step by step.

### Global Variables and Macros

```C
/*
 * the kernel's page table.
 */
pagetable_t kernel_pagetable;

extern char etext[];  // kernel.ld sets this to end of kernel code.

extern char trampoline[]; // trampoline.S
```

- `pagetable_t kernel_pagetable`: This is a global variable that will hold the **root** of the kernel's page table. This page table is used by all processes when they are executing in kernel mode.
- `extern char etext[]` and `extern char trampoline[]`: These are external declarations for the symbol `etext` and `trampoline`. Note that they are actually addresses. The symbol is not defined in C code but by the linker script (`kernel.ld`):

```
  .text : {
    kernel/entry.o(_entry)
    *(.text .text.*)
    . = ALIGN(0x1000);
    _trampoline = .;
    *(trampsec)
    . = ALIGN(0x1000);
    ASSERT(. - _trampoline == 0x1000, "error: trampoline larger than one page");
    PROVIDE(etext = .);
  }
```

`_trampoline = .` sets the `trampoline` symbol to the current location counter (.), which is the address right after the main kernel code, aligned to a page boundary.

`PROVIDE(etext = .)`; sets the `etext` symbol to the location counter's value after the trampoline code has been placed and aligned. This marks the end of all code sections.

So, `trampoline` is the starting address of the trampoline code, and `etext` is the address immediately following all the code. They are not pointers in the C sense but labels that represent addresses.

The following code contains these critical macros:

- `PGSIZE`: page size (4096).

```C
#define PGSIZE 4096 // bytes per page
```

- `MAXVA`: highest valid user virtual address (`1L << (9 + 9 + 9 + 12 - 1)`).

- `PX(level, va)`: extract 9‑bit index for that level.

```C
#define PGSHIFT 12  // bits of offset within a page

// extract the three 9-bit page table indices from a virtual address.
#define PXMASK          0x1FF // 9 bits
#define PXSHIFT(level)  (PGSHIFT+(9*(level)))
#define PX(level, va) ((((uint64) (va)) >> PXSHIFT(level)) & PXMASK)
```

- `PA2PTE(pa)`, `PTE2PA(pte)`: convert between physical address and PTE value.

```C
// shift a physical address to the right place for a PTE.
#define PA2PTE(pa) ((((uint64)pa) >> 12) << 10)
#define PTE2PA(pte) (((pte) >> 10) << 12)
#define PTE_FLAGS(pte) ((pte) & 0x3FF)
```

The lower `12` bits of a physical address represent the offset within a page. The `>> 12` operation strips away the page offset and leaving only the PPN. In a Sv39 PTE, the PPN starts at bit 10, while the lower 10 bits are reserved for status flags. The subsequent `<< 10` operation shifts this PPN into the correct position within a 64-bit PTE.

The `PTE2PA` macro performs the reverse operation, returning the start address of the specific page table.

- `PTE_V`, `PTE_R`, `PTE_W`, `PTE_X`, `PTE_U`: PTE flags (valid, read, write, execute, user).

```C
#define PTE_V (1L << 0) // valid
#define PTE_R (1L << 1)
#define PTE_W (1L << 2)
#define PTE_X (1L << 3)
#define PTE_U (1L << 4) // user can access
```

These flags are stored in the latter 10 bits of a page table entry (44-bits physical page number + 10-bits flags).

- `PGROUNDUP` and `PGROUNDDOWN`: round addresses to page boundaries.

```C
#define PGROUNDUP(sz)  (((sz)+PGSIZE-1) & ~(PGSIZE-1))
#define PGROUNDDOWN(a) (((a)) & ~(PGSIZE-1))
```

For `PGROUNDDOWN(a)`, its purpose is to rounds address `a` down to the nearest lower page boundary. To do that, we clears the lower 12 bits (if `PGSIZE` is `4096 = 2¹²`), so any address within a page maps to the start of that page.

For example, if `a = 0x80123456`, then `PGROUNDDOWN(a) = 0x80123000`.

To `PGROUNDUP(sz)`, it means to rounds size or address `sz` up to the next page boundary (if not already aligned). To do this, we adds `PGSIZE-1` to ensure any offset within a page pushes it to the next page, then clears the lower bits as above.

For example, if `sz = 0x80123456`, then `PGROUNDUP(sz) = 0x80124000`.

> **Why Adding `PGSIZE-1` instead of `PGSIZE`?**
>
> If `sz` is already page-aligned (e.g., `0x1000`), this will round it up to the next page (`0x2000`), which is not what we want. We want it to stay at `0x1000`.
>
> Adding `PGSIZE-1` ensures that already-aligned addresses stay the same, and unaligned addresses round up to the next page. Adding `PGSIZE` would always round up, even if already aligned, which is not desired.

- `MAKE_SATP` / `w_satp` / `sfence_vma`: set `satp` register and flush TLBs.

When switching page tables (e.g., enabling paging or switching processes), the CPU must be told which page table to use (`satp`), and the TLB must be flushed to avoid using stale address translations. This ensures that all memory accesses use the new page table mappings.

### Kernel Page Table Setup

During boot, the system will call `kvminit()`, which will then call `kvmmake()`.

```C
// Initialize the kernel_pagetable, shared by all CPUs.
void
kvminit (void)
{
  kernel_pagetable = kvmmake ();
}
```

`kvmmake()` sets up the kernel's virtual memory by mapping all necessary hardware devices, kernel code/data, the trampoline, and per-process kernel stacks into the kernel's address space, returning the root page table pointer, which is then stored into `kernel_pagetable` we mentioned above.

`kernel_pagetable` is shared by all CPUs.

```C
// Make a direct-map page table for the kernel.
pagetable_t
kvmmake(void)
{
  pagetable_t kpgtbl;

  kpgtbl = (pagetable_t) kalloc();
  memset(kpgtbl, 0, PGSIZE);
```

This part allocates one page of memory for the root page table (`kpgtbl`) and zeroes it out.

```C
  // uart registers
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);

  // virtio mmio disk interface
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
```

This part maps device memory (`UART` and virtio disk) into the kernel's address space with read/write permissions.

> ```C
> #ifdef LAB_NET
>   // PCI-E ECAM (configuration space), for pci.c
>   kvmmap(kpgtbl, 0x30000000L, 0x30000000L, 0x10000000, PTE_R | PTE_W);
>
>   // pci.c maps the e1000's registers here.
>   kvmmap(kpgtbl, 0x40000000L, 0x40000000L, 0x20000, PTE_R | PTE_W);
> #endif
> ```
>
> (Optional, for networking lab) Maps PCIe configuration and network device registers.

```C
  // PLIC
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
```

Maps the Platform-Level Interrupt Controller (PLIC) registers.

```C
  // map kernel text executable and read-only.
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);

  // map kernel data and the physical RAM we'll make use of.
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
```

This maps the kernel code (text) as read/execute only, and maps the kernel data and usable RAM as read/write.

```C
  // map the trampoline for trap entry/exit to
  // the highest virtual address in the kernel.
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);

  // allocate and map a kernel stack for each process.
  proc_mapstacks(kpgtbl);

  return kpgtbl;
}

```

This maps the trampoline code (used for trap entry/exit) at a fixed high address. It allocates and maps a kernel stack for each process.

Returns the initialized kernel page table.

Let's take a look into `kvmmap()` and its relavent functions.

When called into `kvmmap()`, it will then call `mappages()` to do the hard work.

```C
// add a mapping to the kernel page table.
// only used when booting.
// does not flush TLB or enable paging.
void
kvmmap (pagetable_t kpgtbl, uint64 va, uint64 pa, uint64 sz, int perm)
{
  if (mappages (kpgtbl, va, sz, pa, perm) != 0)
    panic ("kvmmap");
}
```

We need to understand `walk()` before digging into `mappages()`.

`walk()` is for navigating page table entry at a given virtual address. In other words, `walk()` is to find the address of the final Page Table Entry (PTE) that maps the provided virtual address.

It will take three arguments:

- `pagetable`: The root of the page table to start the search from.

- `va`: The virtual address to look up.

- `alloc`: A flag. If `alloc` is not zero, the function will create any missing intermediate page-table pages. If it's zero, it will simply fail if a path doesn't exist.

```C
// Return the address of the PTE in page table pagetable
// that corresponds to virtual address va.  If alloc!=0,
// create any required page-table pages.
//
// The risc-v Sv39 scheme has three levels of page-table
// pages. A page-table page contains 512 64-bit PTEs.
// A 64-bit virtual address is split into five fields:
//   39..63 -- must be zero.
//   30..38 -- 9 bits of level-2 index.
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk (pagetable_t pagetable, uint64 va, int alloc)
{
  if (va >= MAXVA)
    panic ("walk");
```

Validate that `va` is not greater than `MAXVA`.

```C
  for (int level = 2; level > 0; level--)
    {
      pte_t *pte = &pagetable[PX (level, va)];
      if (*pte & PTE_V)
        {
          pagetable = (pagetable_t)PTE2PA (*pte);
```

Iterates from the top level (level 2) down to level 1. In each level, uses the `PX(level, va)` macro to extract the 9-bit page table index from the virtual address.

Then, uses extracted index to navigate to the correct page table entry. Stores the address at `pte`. Note that `pte` is a pointer to the actual page table entry, and its value is the address of page table entry.

If the valid flag in `*pte` is set, then update `pagetable` to the address of the next level page table. Macro `PTE2PA` is used for converting page table entry to physical address.

```C
#ifdef LAB_PGTBL
          if (PTE_LEAF (*pte))
            {
              return pte;
            }
#endif
```

In this lab, during level 2 and level 1, if `*pte` is a leaf PTE, it will return its value (address) immediately. This is designed for special use.

In the standard implementation, the code will search to the lowest page table (level 0) and return the address of the leaf PTE there.

> **A Leaf PTE**
>
> A leaf page table entry (PTE) is one that directly maps to a physical page rather than pointing to another page table. The macro `PTE_LEAF (*pte)` will check if `*pte` is a leaf pte.
>
> ```C
> #if defined(LAB_MMAP) || defined(LAB_PGTBL) || defined(LAB_COW)
> #define PTE_LEAF(pte) (((pte) & PTE_R) | ((pte) & PTE_W) | ((pte) & PTE_X))
> #endif
> ```
>
> This section will be compiled if `LAB_MMAP`, `LAB_PGTBL` or `LAB_COW` is set. And it will perform bitwise AND between `pte` and `PTE_R`, `PTE_W` and `PTE_X`. If any of these flags are set, it indicates that this entry is not just a pointer to another page table, we can operate on the address, i.e. a leaf PTE.

```C
        }
      else
        {
          if (!alloc || (pagetable = (pde_t *)kalloc ()) == 0)
            return 0;
          memset (pagetable, 0, PGSIZE);
          *pte = PA2PTE (pagetable) | PTE_V;
        }
    }
  return &pagetable[PX (0, va)];
}
```

If the valid bit isn't set in the `*pte`, indicating that this PTE doesn't point to a valid page table, we should try to allocate a new page table for this PTE.

The code will firstly check if flag `alloc` is set. If `alloc == 0`, the whole function will return `0` immediately, giving a failing signal. If `alloc == 1`, it will try to allocate a new page table by running `kalloc()`, which returns the starting address of the newly-allocated page table.

> Note that the type of return address is casted into `pde_t*`, which is a pointer to page directory entry (PDE).
>
> ```C
> /* In /kernel/type.h */
> typedef uint64 pde_t;
> ```

After successful allocation, the program use `memset (pagetable, 0, PGSIZE);` to clear the whole page table by setting all the value within the range to `0`.

> Note that each PTE is `64` bits (`8` bytes), we have `512` entries in one page table, therefore we need to clear `4096` bytes of memory. This is exactly `PGSIZE`.

Finally, after initializing the page table, the program configures and writes the new PTE value into current PTE by `*pte = PA2PTE (pagetable) | PTE_V;`.

`walkaddr()` looks up a virtual address, returns the physical address or `0` if not mapped.

```C
// Look up a virtual address, return the physical address,
// or 0 if not mapped.
// Can only be used to look up user pages.
uint64
walkaddr (pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    return 0;

  pte = walk (pagetable, va, 0);
  if (pte == 0)
    return 0;
  if ((*pte & PTE_V) == 0)
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA (*pte);
  return pa;
}
```

Now we can finally dig into `mappages()`. `mappages()` establishes a mapping between a range of virtual addresses and a corresponding range of physical addresses within a specific page table. It takes the following arguments:

- The address of a root page table (level 2) for a process `pagetable`
- The starting virtual address to be mapped `va`
- The size of addresses to be mapped `size`
- The starting physical address to be mapped `pa`
- Permission flags `perm`

```C
// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa.
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages (pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    panic ("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    panic ("mappages: size not aligned");

  if (size == 0)
    panic ("mappages: size");
```

It ensures that both the starting virtual address (`va`) and the total size of the mapping are page-aligned and valid.

```C
  a = va;
  last = va + size - PGSIZE;
```

A loop counter `a` is initialized to the starting virtual address. `last = va + size - PGSIZE;` then calculates the address of the last page in the range. For example, if you map one page (`size = PGSIZE`) starting at `va`, `last` will be `va`.

```C
  for (;;)
    {
      if ((pte = walk (pagetable, a, 1)) == 0)
        return -1;
```

The `walk` function is called to navigate the three-level page table and find the address of the Page Table Entry (PTE) for the current virtual address `a`. The `1` as the third argument tells `walk` to allocate any necessary intermediate page-table pages if they don't already exist. If allocation fails (e.g., out of memory), `walk` returns `0`, and `mappages` propagates this failure by returning `-1`.

```C
      if (*pte & PTE_V)
        panic ("mappages: remap");
```

It checks the `PTE_V` (Valid) bit of the found PTE. If this bit is already set, it means this virtual page is already mapped to some physical page. `mappages` treats this as an error and panics, as it's designed to create new mappings, not overwrite existing ones.

```C
      *pte = PA2PTE (pa) | perm | PTE_V;
      if (a == last)
        break;
      a += PGSIZE;
      pa += PGSIZE;
    }
  return 0;
}
```

It constructs the final PTE value and writes it into the page table. The permission flags (like read, write, user-access) are combined using a bitwise OR. The Valid bit is set, officially marking this mapping as active for the MMU.

The loop breaks if the last page has been mapped (`a == last`). Otherwise, both the virtual address (`a`) and the physical address (`pa`) are incremented by PGSIZE to move to the next page in their respective ranges.

### Switch Every CPU's Page Table to the New One

```C
// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart ()
{
  // wait for any previous writes to the page table memory to finish.
  sfence_vma ();
  w_satp (MAKE_SATP (kernel_pagetable));
  // flush stale entries from the TLB.
  sfence_vma ();
}

/* Code below is from /kernel/riscv.h */

// use riscv's sv39 page table scheme.
#define SATP_SV39 (8L << 60)

#define MAKE_SATP(pagetable) (SATP_SV39 | (((uint64)pagetable) >> 12))

// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
}

// supervisor address translation and protection;
// holds the address of the page table.
static inline void
w_satp(uint64 x)
{
  asm volatile("csrw satp, %0" : : "r" (x));
}
```

- `kvminithart()` is called on each CPU (hart) to switch to the kernel's page table and enable paging (virtual memory).

- `sfence_vma()` is a RISC-V instruction that flushes the TLB (Translation Lookaside Buffer), ensuring that any changes to the page tables are visible to the hardware.

- `w_satp()` writes a value to the `satp` register, which tells the CPU which page table to use for address translation.

- `MAKE_SATP(kernel_pagetable)` constructs the correct value for the `satp` register, encoding the paging mode (Sv39) and the physical address of the root page table. It combines the mode and the physical address of the page table root (shifted right by 12, since the lower 12 bits are always zero for page-aligned addresses).

## `kalloc.c` Explanation

> **KALLOC.C EXPLANATION**
>
> ![rain](https://github.com/user-attachments/assets/eca9e17d-f93b-44b2-badf-82e84d3e55d1)

### Global Variables

```C
extern char end[]; // first address after kernel.
                   // defined by kernel.ld.

struct run {
  struct run *next;
};

struct {
  struct spinlock lock;
  struct run *freelist;
} kmem;
```

- `end`: Marks the first address after the kernel in memory. This is defined in the linker script (kernel.ld).
- `kmem`: A structure containing:
  - A spinlock (`kmem.lock`) to ensure thread-safe access to the memory allocator.
  - A pointer to the free list (`kmem.freelist`), which is a linked list of free memory pages.

### Functions

1. `kinit()`: Initializes the memory allocator.

```C
void
kinit()
{
  initlock(&kmem.lock, "kmem");
  freerange(end, (void*)PHYSTOP);
}
```

- Calls `initlock()` to initialize the spinlock for `kmem`.
- Calls `freerange()` to add all available memory pages (from `end` to `PHYSTOP`) to the free list.

2. `freerange(void *pa_start, void *pa_end)`: Adds a range of physical memory pages to the free list.

```C
void
freerange(void *pa_start, void *pa_end)
{
  char *p;
  p = (char*)PGROUNDUP((uint64)pa_start);
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    kfree(p);
}
```

- Aligns the starting address (`pa_start`) to the next page boundary using `PGROUNDUP`.
- Iterates through the memory range in page-sized increments (`PGSIZE`), calling `kfree()` to add each page to the free list.

3. `kfree(void *pa)`: Frees a 4096-byte page of memory and adds it to the free list.

```C
// Free the page of physical memory pointed at by pa,
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);

  r = (struct run*)pa;

  acquire(&kmem.lock);
  r->next = kmem.freelist;
  kmem.freelist = r;
  release(&kmem.lock);
}
```

- Validates the address `pa` to ensure it is page-aligned, within the valid range, and not below `end`.
- Fills the page with junk data (`1`) to catch dangling references.
- Converts the page address to a `struct run` and adds it to the free list:
  - Acquires the spinlock to ensure thread safety.
  - Updates the freelist pointer to include the newly freed page.
  - Releases the spinlock.

> **How the Free List Works?**
> The free list is a singly linked list where each node represents a free memory page. Each node (`struct run`) contains a `next` pointer that links to the next free page. The `kmem.freelist` pointer always points to the head of the list.
>
> Suppose the free list initially contains two pages:
>
> ```
> kmem.freelist -> Page1 -> Page2 -> NULL
> ```
>
> When `kfree()` is called to free `Page3`:
>
> - `Page3->next` is set to `kmem.freelist` (i.e., `Page1`).
> - `kmem.freelist` is updated to point to `Page3`.
>
> The updated free list looks like this:
>
> ```
> kmem.freelist -> Page3 -> Page1 -> Page2 -> NULL
> ```

4. `kalloc()`: Allocates a 4096-byte page of memory.

```C
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
  struct run *r;

  acquire(&kmem.lock);
  r = kmem.freelist;
  if(r)
    kmem.freelist = r->next;
  release(&kmem.lock);

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
  return (void*)r;
}

```

- Acquires the spinlock to access the free list safely.
- Removes the first page from the free list (if available).
- Releases the spinlock.
- If a page was allocated, fills it with junk data (`5`) to catch uninitialized usage.
- Returns the allocated page's address, or `0` if no memory is available.

# Chapter 4: Traps and System Calls

## Fundamental Concept

> **FUNDAMENTAL CONCEPT**
>
> ![Apple TV projector](https://github.com/user-attachments/assets/fccf636a-34c4-419d-a49e-76d94d538551)

A trap happens when CPU sets aside ordinary execution of instruction and force a transfer to the kernel code in charge of the event. There are three kinds of the event that will trigger a trap:

- `ecall` is called
- An exception happens
- A device interrupt

There are 4 stage of handling traps:

1. Hardware actions taken by the RISC-V CPU
2. Assembly instructions preapare the way for kernel C code
3. A C function decides what to do with the trap
4. System call or device driver routine

The kernel code processing traps is called a "handler". And the very first handler is usually written in assembler (rather than C), and sometimes called a "vector".

Although the commonality of three kinds of traps suggests that the kernel could handle traps with a single code path, it turns out convenient to have code for two separate cases:

1. Traps from user space
2. Traps from kernel space

An interrupt is one kind of trap. Unlike synchronous exceptions (including the environment-call exception raised by `ecall`), interrupts arise independently of the currently executing instruction. They are delivered at instruction boundaries when eligible. Examples:

- Timer interrupt
- Keyboard input
- Disk I/O completion

## Registers for Traps

> **REGISTERS FOR TRAPS**
>
> ![Hankyu River](https://github.com/user-attachments/assets/e6a214eb-94f4-41b3-bf7c-d2e18fa0a16d)

Kernel can write the hardware control registers to tell CPU how to deal with traps. Each RISC-V CPU has its set of registers. Kernel can also read them to find out about the trap has occured.

The following registers are important for trap handling. They can be accessed in supervisor or machine mode, but not directly from user mode.

- `stvec`: Supervisor Trap Vector, stores the address of the first kernel handler. When there's a trap, RISC-V jumps here to handle the trap.
- `sepc`: Supervisor Exception Program Counter, stores the value in PC (Program Counter) since PC is written by the value in `stvec`. `sret` (Supervisor Return, return from traps) copies `sepc` to `pc`. The kernel can write `sepc` to control where `sret` goes.
- `scause`: A number is put here to describe the reason of the trap.
- `sscratch`: A scratch CSR used by trap-entry software. In this version of xv6, `uservec` writes user `a0` into `sscratch` with `csrw sscratch, a0`, freeing `a0` to address the trapframe. Hardware does not perform this save automatically.
- `sstatus`: A set of bits showing the status of the kernel. The details are defined in `riscv.h`:

```C
// Supervisor Status Register, sstatus

#define SSTATUS_SPP (1L << 8)  // Previous mode, 1=Supervisor, 0=User
#define SSTATUS_SPIE (1L << 5) // Supervisor Previous Interrupt Enable
#define SSTATUS_UPIE (1L << 4) // User Previous Interrupt Enable
#define SSTATUS_SIE (1L << 1)  // Supervisor Interrupt Enable
#define SSTATUS_UIE (1L << 0)  // User Interrupt Enable
```

- `SIE` controls whether interrupt is enabled in supervisor mode.
- `SPIE` stores the value of `SIE` when a trap occurs, and restores into `SIE` when `sret` executes.
- `SPP` records the value of privilege level before entering supervisor mode.

> Go to [Reference: RISC-V Registers](#risc-v-registers) for more information.

The interrupt eligibility rules are defined in the [RISC-V supervisor specification](https://docs.riscv.org/reference/isa/priv/supervisor.html).

## Trap Handling Procedure

> **TRAP HANDLING PROCEDURE**
>
> ![Morning](https://github.com/user-attachments/assets/741ccc67-25c8-4bb7-bd81-31e9fbbc10a9)

### Hardware

An interrupt becoming pending and the CPU taking it are separate events. A pending interrupt waits until it is eligible. The description here covers traps into supervisor mode in xv6; an interrupt handled in machine mode uses the corresponding machine-mode registers instead.

#### When Can an Interrupt Be Taken?

For a supervisor interrupt, the corresponding pending bit in `sip` and enable bit in `sie` must both be set. While the CPU runs in S-mode, `sstatus.SIE` must also be `1`. While it runs in U-mode, `sstatus.SIE` does not block entry into S-mode. xv6's `start()` configures interrupt delegation through `mideleg`.

Do not confuse the single `SIE` bit in `sstatus` with the `sie` register, which enables individual interrupt types. For example, `sie.SEIE` enables supervisor external interrupts; the PLIC handles the individual external device sources.

#### What Does Hardware Save and Change?

Once a trap into S-mode is taken, these are the relevant hardware effects. This is a conceptual list of state changes, not instructions executed by xv6 or a required internal CPU ordering:

```text
sstatus.SPIE ← old sstatus.SIE
sstatus.SIE  ← 0
sepc         ← interrupted instruction address
sstatus.SPP  ← previous privilege mode (0 = U-mode, 1 = S-mode)
scause       ← trap cause
stval        ← trap-specific information
current mode ← S-mode
pc           ← stvec.BASE                  (Direct mode, used by xv6)
```

`SPIE` preserves the previous interrupt-enable state before `SIE` is cleared. `SPP` preserves the previous mode. `sepc` is the saved execution address; `scause` tells the handler why it was entered. `stval` supplies additional information for some exceptions, such as a faulting address.

For a normal interrupt, execution resumes at the saved address. Hardware does not automatically add `4` to `sepc`. For an `ecall`, xv6's `usertrap()` advances the saved address by `4` in software to skip the environment-call instruction.

The same trap-entry state changes also apply to synchronous exceptions into S-mode. Exceptions are not masked by interrupt-enable bits.

These rules come from the RISC-V specification's [supervisor status, trap vector, and interrupt registers](https://docs.riscv.org/reference/isa/v20260120/priv/supervisor.html) and [machine-level trap delegation](https://docs.riscv.org/reference/isa/v20260120/priv/machine.html).

#### Where Does `stvec` Point in xv6?

`stvec` contains a base address and a mode field. xv6 uses Direct mode: all S-mode traps go to the configured base. In the optional Vectored mode, interrupts instead enter at `BASE + 4 × cause`; synchronous exceptions still enter at `BASE`.

In xv6, the base is an assembly entry point. It does not point directly to the C function `usertrap()`:

```mermaid
flowchart TD
    A["Eligible interrupt is taken"] --> B["Hardware saves trap state and enters S-mode"]
    B --> C["Hardware jumps to stvec.BASE"]
    C --> D["Trap from user mode: uservec in trampoline.S"]
    C --> E["Trap from kernel mode: kernelvec in kernelvec.S"]
    D --> F["Assembly saves user registers, selects kernel stack and page table"]
    F --> G["Assembly calls usertrap in trap.c"]
    E --> H["Assembly saves registers on the current kernel stack"]
    H --> I["Assembly calls kerneltrap in trap.c"]
```

The two branches show the entries that xv6 has configured for normal user and kernel execution. Hardware follows the current `stvec` value; it does not choose between these function names by itself.

Before returning to user mode, `prepare_return()` installs the trampoline address of `uservec`:

```C
// kernel/trap.c: prepare_return()
uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
w_stvec(trampoline_uservec);
```

Once `uservec` has entered the kernel and called `usertrap()`, `usertrap()` changes the destination for subsequent traps:

```C
// kernel/trap.c: usertrap()
w_stvec((uint64)kernelvec);
```

`trapinithart()` also installs `kernelvec` during boot. These addresses are aligned so the mode bits are zero, selecting Direct mode.

#### What Must Software Still Do?

Hardware updates the trap CSRs and execution mode, but it does not save the general-purpose registers (`ra`, `sp`, `a0`, and so on), select a kernel stack, or change `satp` to the kernel page table. xv6's assembly entry code handles the required work. Hardware also does not claim or complete a PLIC interrupt; `devintr()` does that later in software.

On return, software restores the general-purpose registers and prepares `sepc`, `SPP`, and `SPIE`. The `sret` instruction resumes at `sepc`, selects the mode recorded in `SPP`, restores `SIE` from `SPIE`, then sets `SPIE` to `1` and clears `SPP` to `0`. xv6 deliberately prepares these fields for its intended return, rather than assuming every saved value can be used unchanged.

For the device-handler path after trap entry, see [Chapter 6: Printing the Shell Prompt](#printing-the-shell-prompt).

### Trap from User Space

![WIKIC4UserSpaceTrap](https://github.com/user-attachments/assets/07addaae-7b20-4afd-81b2-1e825f0fbc07)

For a trap from user mode, hardware enters S-mode and jumps to the trampoline address installed in `stvec`. The `uservec` assembly code in `trampoline.S` then begins the software part of trap handling:

```asm
        #
        # low-level code to handle traps from user space into
        # the kernel, and returns from kernel to user.
        #
        # the kernel maps the page holding this code
        # at the same virtual address (TRAMPOLINE)
        # in user and kernel space so that it continues
        # to work when it switches page tables.
        # kernel.ld causes this code to start at
        # a page boundary.
        #

#include "riscv.h"
#include "memlayout.h"

.section trampsec
.globl trampoline
.globl usertrap
trampoline:
.align 4
.globl uservec
uservec:
	#
        # trap.c sets stvec to point here, so
        # traps from user space start here,
        # in supervisor mode, but with a
        # user page table.
        #
```

`trap.c` sets `stvec` to point to `uservec` before every process return to the user space. We will look into that in detail shortly.

A trapframe is a memory region in the address space of every user process to save registers before switching to kernel. It's located just below the trampoline page:

![WIKIC4Trapframe](https://github.com/user-attachments/assets/e08ef08a-8ec4-4d40-9d9c-e70a9a7eda27)

Trapframe is defined in `kernel/proc.h`:

```C
// per-process data for the trap handling code in trampoline.S.
// sits in a page by itself just under the trampoline page in the
// user page table. not specially mapped in the kernel page table.
// uservec in trampoline.S saves user registers in the trapframe,
// then initializes registers from the trapframe's
// kernel_sp, kernel_hartid, kernel_satp, and jumps to kernel_trap.
// prepare_return() and userret in trampoline.S set up
// the trapframe's kernel_*, restore user registers from the
// trapframe, switch to the user page table, and enter user space.
// the trapframe includes callee-saved user registers like s0-s11 because the
// return-to-user path via prepare_return() doesn't return through
// the entire kernel call stack.
struct trapframe {
  /*   0 */ uint64 kernel_satp;   // kernel page table
  /*   8 */ uint64 kernel_sp;     // top of process's kernel stack
  /*  16 */ uint64 kernel_trap;   // usertrap()
  /*  24 */ uint64 epc;           // saved user program counter
  /*  32 */ uint64 kernel_hartid; // saved kernel tp
  /*  40 */ uint64 ra;
  /*  48 */ uint64 sp;
  /*  56 */ uint64 gp;
  /*  64 */ uint64 tp;
  /*  72 */ uint64 t0;
  /*  80 */ uint64 t1;
  /*  88 */ uint64 t2;
  /*  96 */ uint64 s0;
  /* 104 */ uint64 s1;
  /* 112 */ uint64 a0;
  /* 120 */ uint64 a1;
  /* 128 */ uint64 a2;
  /* 136 */ uint64 a3;
  /* 144 */ uint64 a4;
  /* 152 */ uint64 a5;
  /* 160 */ uint64 a6;
  /* 168 */ uint64 a7;
  /* 176 */ uint64 s2;
  /* 184 */ uint64 s3;
  /* 192 */ uint64 s4;
  /* 200 */ uint64 s5;
  /* 208 */ uint64 s6;
  /* 216 */ uint64 s7;
  /* 224 */ uint64 s8;
  /* 232 */ uint64 s9;
  /* 240 */ uint64 s10;
  /* 248 */ uint64 s11;
  /* 256 */ uint64 t3;
  /* 264 */ uint64 t4;
  /* 272 */ uint64 t5;
  /* 280 */ uint64 t6;
};
```

`uservec` in `trampoline.S` will save all user registers to the process's trapframe before calling `usertrap()`:

```asm
uservec:
	#
        # trap.c sets stvec to point here, so
        # traps from user space start here,
        # in supervisor mode, but with a
        # user page table.
        #

        # save user a0 in sscratch so
        # a0 can be used to get at TRAPFRAME.
        csrw sscratch, a0

        # each process has a separate p->trapframe memory area,
        # but it's mapped to the same virtual address
        # (TRAPFRAME) in every process's user page table.
        li a0, TRAPFRAME
```

Since we have to store the location of trapframe ----`TRAPFRAME`---- in a general purpose register to use it, a CSR register's value (`sscratch`) is swapped with general purpose register `a0` to store the value in `a0`. And then we can safely load `TRAPFRAME` to `a0`.

We can use the value in `a0` as the base of the trapframe from now.

```asm
        # save the user registers in TRAPFRAME
        sd ra, 40(a0)
        sd sp, 48(a0)
        sd gp, 56(a0)
        sd tp, 64(a0)
        sd t0, 72(a0)
        sd t1, 80(a0)
        sd t2, 88(a0)
        sd s0, 96(a0)
        sd s1, 104(a0)
        sd a1, 120(a0)
        sd a2, 128(a0)
        sd a3, 136(a0)
        sd a4, 144(a0)
        sd a5, 152(a0)
        sd a6, 160(a0)
        sd a7, 168(a0)
        sd s2, 176(a0)
        sd s3, 184(a0)
        sd s4, 192(a0)
        sd s5, 200(a0)
        sd s6, 208(a0)
        sd s7, 216(a0)
        sd s8, 224(a0)
        sd s9, 232(a0)
        sd s10, 240(a0)
        sd s11, 248(a0)
        sd t3, 256(a0)
        sd t4, 264(a0)
        sd t5, 272(a0)
        sd t6, 280(a0)
```

Until now, all 32 user registers except `a0` and `x0` are stored in the process's trapframe. `x0` is always 0, so there's no need to save it.

> See [Reference: RISC-V Registers](#risc-v-registers) for more information about RISC-V registers.

```asm
	# save the user a0 in p->trapframe->a0
        csrr t0, sscratch
        sd t0, 112(a0)
```

`a0` is also stored.

The kernel has previously prepared trapframe (before every process return from kernel space to user space, we will introduce it shortly) to include some useful values for `uservec`. Now we need to load them to the registers:

```asm
        # initialize kernel stack pointer, from p->trapframe->kernel_sp
        ld sp, 8(a0)

        # make tp hold the current hartid, from p->trapframe->kernel_hartid
        ld tp, 32(a0)

        # load the address of usertrap(), from p->trapframe->kernel_trap
        ld t0, 16(a0)

        # fetch the kernel page table address, from p->trapframe->kernel_satp.
        ld t1, 0(a0)

        # wait for any previous memory operations to complete, so that
        # they use the user page table.
        sfence.vma zero, zero

        # install the kernel page table.
        csrw satp, t1

        # flush now-stale user entries from the TLB.
        sfence.vma zero, zero

        # call usertrap()
        jalr t0
```

Note that after `csrw satp, t1`, the page table switch from user pagetable to kernel pagetable. Since the trampoline page is mapped at the same virtual address in both:

- Every user process's page table
- The kernel page table

So after the switch, PC is still pointing to a valid virtual address because the trampoline page exists at the same location in both page tables.

Note that after the switch, it's kernel page table who is translating virtual addresses to physical addresses.

`jalr t0` jumps to the `usertrap()` (kernel code), which is properly mapped in the kernel page table.

`usertrap()` will:

1. Check if trap is from user space

```C
//
// handle an interrupt, exception, or system call from user space.
// called from, and returns to, trampoline.S
// return value is user satp for trampoline.S to switch to.
//
uint64
usertrap(void)
{
  int which_dev = 0;

  if((r_sstatus() & SSTATUS_SPP) != 0)
    panic("usertrap: not from user mode");
```

2. Route subsequent S-mode traps through `kernelvec` by writing its address to `stvec`. This assembly entry saves registers and calls the C handler `kerneltrap()`.

```C
  // send interrupts and exceptions to kerneltrap(),
  // since we're now in the kernel.
  w_stvec((uint64)kernelvec);  //DOC: kernelvec
```

> Between entering `uservec` and installing `kernelvec`, `stvec` still points to `uservec`. Hardware has cleared `sstatus.SIE`, so another S-mode interrupt cannot interrupt this S-mode entry path. xv6 installs `kernelvec` and saves critical trap state before enabling interrupts. Synchronous exceptions remain possible, so the early entry code must also avoid faults.

3. Save user PC in `sepc` to `trapframe->epc`, because if there's another trap happening during kernel code, `sepc` will be overwritten again by the hardware. Hardware saved this execution address in `sepc` on trap entry.

```C
  struct proc *p = myproc();

  // save user program counter.
  p->trapframe->epc = r_sepc();
```

4. Identify type of trap (system call, device interrupt, invalid operation (page fault) and unknown traps) and do specific operation

```C
  if(r_scause() == 8){
    // system call

    if(killed(p))
      kexit(-1);

    // sepc points to the ecall instruction,
    // but we want to return to the next instruction.
    p->trapframe->epc += 4;

    // an interrupt will change sepc, scause, and sstatus,
    // so enable only now that we're done with those registers.
    intr_on();

    syscall();
  } else if((which_dev = devintr()) != 0){
    // ok
  } else if((r_scause() == 15 || r_scause() == 13) &&
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    // page fault on lazily-allocated page
  } else {
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    setkilled(p);
  }

  if(killed(p))
    kexit(-1);
```

5. Call `prepare_return()`

```C
  // give up the CPU if this is a timer interrupt.
  if(which_dev == 2)
    yield();

  prepare_return();
```

> `prepare_return()` will set up trapframe and control registers for a return to user space. It will:
>
> 1. Write register `stvec` with the address of `uservec` in trampoline
>
> ```C
> void
> prepare_return(void)
> {
>   struct proc *p = myproc();
>
>   // we're about to switch the destination of traps from
>   // kerneltrap() to usertrap(). because a trap from kernel
>   // code to usertrap would be a disaster, turn off interrupts.
>   intr_off();
>
>   // send syscalls, interrupts, and exceptions to uservec in trampoline.S
>   uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
>   w_stvec(trampoline_uservec);
> ```
>
> 2. Prepare information for the next trap
>
> ```C
>   // set up trapframe values that uservec will need when
>   // the process next traps into the kernel.
>   p->trapframe->kernel_satp = r_satp();         // kernel page table
>   p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
>   p->trapframe->kernel_trap = (uint64)usertrap;
>   p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
>
>   // set up the registers that trampoline.S's sret will use
>   // to get to user space.
> ```
>
> 3. Change the privilege mode to user
>
> 4. Restore `sepc` register
>
> ```C
>   // set S Previous Privilege mode to User.
>   unsigned long x = r_sstatus();
>   x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
>   x |= SSTATUS_SPIE; // enable interrupts in user mode
>   w_sstatus(x);
>
>   // set S Exception Program Counter to the saved user pc.
>   w_sepc(p->trapframe->epc);
> }
> ```

6. Return the user page table address in `a0`, go back to trampoline

```C
  // the user page table to switch to, for trampoline.S
  uint64 satp = MAKE_SATP(p->pagetable);

  // return to trampoline.S; satp value in a0.
  return satp;
}
```

After returning to the trampoline, the program continues to execute `userret`, which restore user page table and registers and then call `sret` to go back to user space:

```asm
.globl userret
userret:
        # usertrap() returns here, with user satp in a0.
        # return from kernel to user.

        # switch to the user page table.
        sfence.vma zero, zero
        csrw satp, a0
        sfence.vma zero, zero

        li a0, TRAPFRAME

        # restore all but a0 from TRAPFRAME
        ld ra, 40(a0)
        ld sp, 48(a0)
        ld gp, 56(a0)
        ld tp, 64(a0)
        ld t0, 72(a0)
        ld t1, 80(a0)
        ld t2, 88(a0)
        ld s0, 96(a0)
        ld s1, 104(a0)
        ld a1, 120(a0)
        ld a2, 128(a0)
        ld a3, 136(a0)
        ld a4, 144(a0)
        ld a5, 152(a0)
        ld a6, 160(a0)
        ld a7, 168(a0)
        ld s2, 176(a0)
        ld s3, 184(a0)
        ld s4, 192(a0)
        ld s5, 200(a0)
        ld s6, 208(a0)
        ld s7, 216(a0)
        ld s8, 224(a0)
        ld s9, 232(a0)
        ld s10, 240(a0)
        ld s11, 248(a0)
        ld t3, 256(a0)
        ld t4, 264(a0)
        ld t5, 272(a0)
        ld t6, 280(a0)

	# restore user a0
        ld a0, 112(a0)

        # return to user mode and user pc.
        # prepare_return() set up sstatus and sepc.
        sret
```

> `prepare_return()` will set up register `stvec` and trapframe for the next trap. However, how does the very first trap work?
>
> Recall [the boot sequence of xv6](#boot-sequence), in `main.c` it calls:
>
> ```C
> trapinithart();  // install kernel trap vector
> ```
>
> which set register `stvec` to `kerneltrap()`, since we are still in the kernel:
>
> ```C
> // set up to take exceptions and traps while in the kernel.
> void
> trapinithart(void)
> {
>   w_stvec((uint64)kernelvec);
> }
> ```
>
> Then, `main.c` calls `userinit()`, which then calls `allocproc()` to set up context to execute at `forkret()`:
>
> ```C
> // main.c
>
> userinit();      // first user process
>
> // proc.c
>
> // Set up first user process.
> void
> userinit(void)
> {
>   struct proc *p;
>
>   p = allocproc();
>   initproc = p;
>
>   p->cwd = namei("/");
>
>   p->state = RUNNABLE;
>
>   release(&p->lock);
> }
>
> // Look in the process table for an UNUSED proc.
> // If found, initialize state required to run in the kernel,
> // and return with p->lock held.
> // If there are no free procs, or a memory allocation fails, return 0.
> static struct proc*
> allocproc(void)
> {
>   struct proc *p;
>
> /* Existing code ... */
>
>   // Set up new context to start executing at forkret,
>   // which returns to user space.
>   memset(&p->context, 0, sizeof(p->context));
>   p->context.ra = (uint64)forkret;
>   p->context.sp = p->kstack + PGSIZE;
>
>   return p;
> }
> ```
>
> Note that it doesn't jump to `forkret()` directly in this step, `allocproc()` only stores the address of function `forkret()` to `context.ra` of `struct proc`:
>
> ```C
> // Per-process state
> struct proc {
>   struct spinlock lock;
>
>   // p->lock must be held when using these:
>   enum procstate state;        // Process state
>   void *chan;                  // If non-zero, sleeping on chan
>   int killed;                  // If non-zero, have been killed
>   int xstate;                  // Exit status to be returned to parent's wait
>   int pid;                     // Process ID
>
>   // wait_lock must be held when using this:
>   struct proc *parent;         // Parent process
>
>   // these are private to the process, so p->lock need not be held.
>   uint64 kstack;               // Virtual address of kernel stack
>   uint64 sz;                   // Size of process memory (bytes)
>   pagetable_t pagetable;       // User page table
>   struct trapframe *trapframe; // data page for trampoline.S
>   struct context context;      // swtch() here to run process
>   struct file *ofile[NOFILE];  // Open files
>   struct inode *cwd;           // Current directory
>   char name[16];               // Process name (debugging)
> };
>
> // Saved registers for kernel context switches.
> struct context {
>   uint64 ra;
>   uint64 sp;
>
>   // callee-saved
>   uint64 s0;
>   uint64 s1;
>   uint64 s2;
>   uint64 s3;
>   uint64 s4;
>   uint64 s5;
>   uint64 s6;
>   uint64 s7;
>   uint64 s8;
>   uint64 s9;
>   uint64 s10;
>   uint64 s11;
> };
> ```
>
> `allocproc()` will then return to `userinit()` and then return to `main.c`:
>
> ```C
> // main.c
> // start() jumps here in supervisor mode on all CPUs.
> void
> main()
> {
>   if(cpuid() == 0){
>     consoleinit();
>     printfinit();
>     printf("\n");
>     printf("xv6 kernel is booting\n");
>     printf("\n");
>     kinit();         // physical page allocator
>     kvminit();       // create kernel page table
>     kvminithart();   // turn on paging
>     procinit();      // process table
>     trapinit();      // trap vectors
>     trapinithart();  // install kernel trap vector
>     plicinit();      // set up interrupt controller
>     plicinithart();  // ask PLIC for device interrupts
>     binit();         // buffer cache
>     iinit();         // inode table
>     fileinit();      // file table
>     virtio_disk_init(); // emulated hard disk
>     userinit();      // first user process
>     __sync_synchronize();
>     started = 1;
>   } else {
>     while(started == 0)
>       ;
>     __sync_synchronize();
>     printf("hart %d starting\n", cpuid());
>     kvminithart();    // turn on paging
>     trapinithart();   // install kernel trap vector
>     plicinithart();   // ask PLIC for device interrupts
>   }
>
>   scheduler();
> }
> ```
>
> After all initialization is done, `scheduler()` will choose what process to run and switch to the selected process by `swtch(&c->context, &p->context)`:
>
> ```C
> // Per-CPU process scheduler.
> // Each CPU calls scheduler() after setting itself up.
> // Scheduler never returns.  It loops, doing:
> //  - choose a process to run.
> //  - swtch to start running that process.
> //  - eventually that process transfers control
> //    via swtch back to the scheduler.
> void
> scheduler(void)
> {
>   struct proc *p;
>   struct cpu *c = mycpu();
>
>   c->proc = 0;
>   for(;;){
>     // The most recent process to run may have had interrupts
>     // turned off; enable them to avoid a deadlock if all
>     // processes are waiting. Then turn them back off
>     // to avoid a possible race between an interrupt
>     // and wfi.
>     intr_on();
>     intr_off();
>
>     int found = 0;
>     for(p = proc; p < &proc[NPROC]; p++) {
>       acquire(&p->lock);
>       if(p->state == RUNNABLE) {
>         // Switch to chosen process.  It is the process's job
>         // to release its lock and then reacquire it
>         // before jumping back to us.
>         p->state = RUNNING;
>         c->proc = p;
>         swtch(&c->context, &p->context);
>
>         // Process is done running for now.
>         // It should have changed its p->state before coming back.
>         c->proc = 0;
>         found = 1;
>       }
>       release(&p->lock);
>     }
>     if(found == 0) {
>       // nothing to run; stop running on this core until an interrupt.
>       asm volatile("wfi");
>     }
>   }
> }
> ```
>
> `swtch` is written in assembly in `swtch.S`:
>
> ```asm
> # Context switch
> #
> #   void swtch(struct context *old, struct context *new);
> #
> # Save current registers in old. Load from new.
>
>
> .globl swtch
> swtch:
>         sd ra, 0(a0)
>         sd sp, 8(a0)
>         sd s0, 16(a0)
>         sd s1, 24(a0)
>         sd s2, 32(a0)
>         sd s3, 40(a0)
>         sd s4, 48(a0)
>         sd s5, 56(a0)
>         sd s6, 64(a0)
>         sd s7, 72(a0)
>         sd s8, 80(a0)
>         sd s9, 88(a0)
>         sd s10, 96(a0)
>         sd s11, 104(a0)
>
>         ld ra, 0(a1)
>         ld sp, 8(a1)
>         ld s0, 16(a1)
>         ld s1, 24(a1)
>         ld s2, 32(a1)
>         ld s3, 40(a1)
>         ld s4, 48(a1)
>         ld s5, 56(a1)
>         ld s6, 64(a1)
>         ld s7, 72(a1)
>         ld s8, 80(a1)
>         ld s9, 88(a1)
>         ld s10, 96(a1)
>         ld s11, 104(a1)
>
>         ret
> ```
>
> `ret` will return to the address in register `ra`, and `ra` has been set by `ld ra, 0(a1)`.
>
> `a1` stores the address of `struct context new`, which is `&p->context` in the C code. `0(a1)` is the value of `context.ra`, shown in the definition of `struct context`.
>
> Therefore, `ra` is now loaded with the address of what has been saved in `context.ra`, which is the address of `forkret()`. The code will now jump to `forkret()`:
>
> ```C
> // A fork child's very first scheduling by scheduler()
> // will swtch to forkret.
> void
> forkret(void)
> {
>   /* Existing code ... */
>   // return to user space, mimicing usertrap()'s return.
>   prepare_return();
>   uint64 satp = MAKE_SATP(p->pagetable);
>   uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
>   ((void (*)(uint64))trampoline_userret)(satp);
> }
> ```
>
> `forkret()` will jump to `prepare_return()` to mimic `usertrap()`'s return, to enter user space.
>
> The initialization of every process will thus happen here in `prepare_return()`.

### Trap from Kernel Space

We can see from the previous demonstration that once entering or initializing in kernel space, register `stvec` will be set to `kernelvec`, which means interrupts and traps happening during kernel space will be sent to `kernelvec` in `kernelvec.S`:

```asm
        #
        # interrupts and exceptions while in supervisor
        # mode come here.
        #
        # the current stack is a kernel stack.
        # push registers, call kerneltrap().
        # when kerneltrap() returns, restore registers, return.
        #
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256

        # save caller-saved registers.
        sd ra, 0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
        sd tp, 24(sp)
        sd t0, 32(sp)
        sd t1, 40(sp)
        sd t2, 48(sp)
        sd a0, 72(sp)
        sd a1, 80(sp)
        sd a2, 88(sp)
        sd a3, 96(sp)
        sd a4, 104(sp)
        sd a5, 112(sp)
        sd a6, 120(sp)
        sd a7, 128(sp)
        sd t3, 216(sp)
        sd t4, 224(sp)
        sd t5, 232(sp)
        sd t6, 240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
```

Since `kernelvec` is only triggered when in kernel space, so we can rely on `satp` to point to the kernel page table, and `sp` to point to a valid kernel stack.

> `kernelvec` stores all registers in the stack, but `uservec` stores them in the trapframe, that's because at the moment of traps happening in the user space:
>
> - `sp` points to the user's stack in the user process's address space, it's not trustworthy
> - We don't yet have access to the kernel stack of the current user process, it's stored in the trapframe
>
> For more details about address space, go to [Chapter 2: Address Space](#address-space).

`kernelvec` pushes all 32 registers in the stack of interrupted kernel thread, and then calls `kerneltrap()`, a C function in `trap.c` to deal with traps from kernel space:

> If the trap causes a switch to a different thread, the trap will actually return from the stack of the new thread, leaving the interrupted thread's saved registers safely on its stack.

`kerneltrap()` is only designed for one type of trap, device interrupt. It will call `devintr()` to deal with it.

If the trap is not device interrupt, it must be an exception and due to a bug in the kernel code, such as the kernel code is trying to use an invalid pointer. In that case, there's no way to recover from that situation. So it calls `panic()` and halts.

```C
// interrupts and exceptions from kernel code go here via kernelvec,
// on whatever the current kernel stack is.
void
kerneltrap()
{
  int which_dev = 0;
  uint64 sepc = r_sepc();
  uint64 sstatus = r_sstatus();
  uint64 scause = r_scause();

  if((sstatus & SSTATUS_SPP) == 0)
    panic("kerneltrap: not from supervisor mode");
  if(intr_get() != 0)
    panic("kerneltrap: interrupts enabled");

  if((which_dev = devintr()) == 0){
    // interrupt or trap from an unknown source
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    panic("kerneltrap");
  }

  // give up the CPU if this is a timer interrupt.
  if(which_dev == 2 && myproc() != 0)
    yield();

  // the yield() may have caused some traps to occur,
  // so restore trap registers for use by kernelvec.S's sepc instruction.
  w_sepc(sepc);
  w_sstatus(sstatus);
}
```

`kerneltrap()` will return to `kernelvec.S` again to continue executing. `kernelvec` restores all registers and clears the stack, and then return to kernel code who caused the trap:

```asm
        # restore registers.
        ld ra, 0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
        ld t1, 40(sp)
        ld t2, 48(sp)
        ld a0, 72(sp)
        ld a1, 80(sp)
        ld a2, 88(sp)
        ld a3, 96(sp)
        ld a4, 104(sp)
        ld a5, 112(sp)
        ld a6, 120(sp)
        ld a7, 128(sp)
        ld t3, 216(sp)
        ld t4, 224(sp)
        ld t5, 232(sp)
        ld t6, 240(sp)

        addi sp, sp, 256

        # return to whatever we were doing in the kernel.
        sret
```

## System Calls Arguments

> **SYSTEM CALLS ARGUMENTS**
>
> ![shiroiyuki](https://github.com/user-attachments/assets/acf10804-4155-46cc-9894-4f1ac3c4e08f)

System call arguments start out in the user registers, and are then moved to the trap frame by the kernel trap code.

### `argint`, `argaddr`, `argfd` and `argraw`

The kernel functions `argint`, `argaddr`, and `argfd` retrieve the n ’th system call argument from the trap frame as an integer, pointer, or a file descriptor. Among them, `argint` and `argaddr` will call `argraw` in `/kernel/syscall.c` to retrieve the raw data stored in the registers:

```C
/* Return 64 bits value from registers directly */
static uint64
argraw (int n)
{
  struct proc *p = myproc ();
  switch (n)
    {
    case 0:
      return p->trapframe->a0;
    case 1:
      return p->trapframe->a1;
    case 2:
      return p->trapframe->a2;
    case 3:
      return p->trapframe->a3;
    case 4:
      return p->trapframe->a4;
    case 5:
      return p->trapframe->a5;
    }
  panic ("argraw");
  return -1;
}

// Fetch the nth 32-bit system call argument.
/* Cast the raw data value to int */
void
argint (int n, int *ip)
{
  *ip = argraw (n);
}

// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
/* View the raw data value as pointer */
void
argaddr (int n, uint64 *ip)
{
  *ip = argraw (n);
}
```

`argfd` will take `pfd`(pointer to file descriptor) and `pf` (pointer to file structure) as input.

```C
static int
argfd(int n, int *pfd, struct file **pf)
{
  int fd;
  struct file *f;

  argint(n, &fd);
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    return -1;
  if(pfd)
    *pfd = fd;
  if(pf)
    *pf = f;
  return 0;
}
```

The function does:

1. Fetch the nth system call argument as an integer:

```C
argint(n, &fd);
```

This gets the file descriptor number (`fd`) from the system call arguments.

2. Validate the file descriptor:

- `fd < 0 || fd >= NOFILE`: Checks if fd is within valid range.

> `NOFILE` is defined in `param.h`:
>
> ```C
> #define NPROC        64  // maximum number of processes
> #define NCPU          8  // maximum number of CPUs
> #define NOFILE       16  // open files per process
> #define NFILE       100  // open files per system
> /* Existing code ... */
> ```

- `(f=myproc()->ofile[fd]) == 0`: Checks if the file descriptor corresponds to an open file by retrieving the `struct file` pointer from the process's open file table. If the pointer is null, the file is not open.

> `myproc()` in `/kernel/proc.c` will return the current `struct proc *`, or zero if none.
>
> ```C
> struct proc*
> myproc(void)
> {
>   push_off();
>   struct cpu *c = mycpu();
>   struct proc *p = c->proc;
>   pop_off();
>   return p;
> }
> ```
>
> `ofile[fd]` declared in `/kernel/proc.h` will keep track of all opened files within its process.
>
> ```C
>   struct file *ofile[NOFILE];  // Open files
> ```

3. If invalid, Returns `-1` to indicate an error.

If valid:

- If `pfd` is not `NULL`, stores the file descriptor number in `*pfd`.
- If `pf` is not `NULL`, stores the pointer to the struct file in `*pf`.
- Returns `0` for success.

### Read or Write Passed Pointer

Some system calls pass pointers as arguments, and the kernel must use those pointers to read or write user memory. The `write` system call, for example, passes the kernel a user-space pointer to the data to be written. Such pointers pose two challenges:

1. First, the user program may be buggy or malicious, and may pass the kernel an invalid pointer or a pointer intended to trick the kernel into accessing kernel memory instead of user memory.

2. Second, the xv6 kernel page table mappings are not the same as the user page table mappings, so the kernel cannot use ordinary instructions to load or store from user-supplied addresses.

In other words, when a user program passes a pointer (e.g., a string or buffer) to a system call, the kernel must safely access the memory at that address. We will see how kernel does this with the example of `fetchstr` in `/kernel/syscall.c`.

`fetchstr` takes the user-program-provided address `addr`, a buffer to be written `buf` and the maximum byte to be written `max` as arguments:

```C
// Fetch the nul-terminated string at addr from the current process.
// Returns length of string, not including nul, or -1 for error.
int
fetchstr (uint64 addr, char *buf, int max)
{
  struct proc *p = myproc ();
  if (copyinstr (p->pagetable, buf, addr, max) < 0)
    return -1;
  return strlen (buf);
}
```

We can see that it calls `copyinstr` to do the hard work, and if succeed, return the actual length of fetched string.

Let's take a look into `copyinstr` in `/kernel/vm.c`:

The function takes user process's page table `pagetable`, the address to be written `dst`, the user-provided virtual address `srcva` and max bytes to written `max` as arguments.

```C
// Copy a null-terminated string from user to kernel.
// Copy bytes to dst from virtual address srcva in a given page table,
// until a '\0', or max.
// Return 0 on success, -1 on error.
int
copyinstr (pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while (got_null == 0 && max > 0)
    {
      va0 = PGROUNDDOWN (srcva);
      pa0 = walkaddr (pagetable, va0);
      if (pa0 == 0)
        return -1;
      n = PGSIZE - (srcva - va0);
      if (n > max)
        n = max;

      char *p = (char *)(pa0 + (srcva - va0));
      while (n > 0)
        {
          if (*p == '\0')
            {
              *dst = '\0';
              got_null = 1;
              break;
            }
          else
            {
              *dst = *p;
            }
          --n;
          --max;
          p++;
          dst++;
        }

      srcva = va0 + PGSIZE;
    }
  if (got_null)
    {
      return 0;
    }
  else
    {
      return -1;
    }
}
```

Since `pagetable` is not the current page table, `copyinstr` uses `walkaddr` (which calls walk) to look up `srcva` in `pagetable`, yielding physical address `pa0`.

> `walkaddr` takes user process's page table `pagetable` and user-provided virtual address `va` as arguments:
>
> ```C
> // Look up a virtual address, return the physical address,
> // or 0 if not mapped.
> // Can only be used to look up user pages.
> uint64
> walkaddr (pagetable_t pagetable, uint64 va)
> {
>   pte_t *pte;
>   uint64 pa;
>
>   if (va >= MAXVA)
>     return 0;
>
>   pte = walk (pagetable, va, 0);
>   if (pte == 0)
>     return 0;
>   if ((*pte & PTE_V) == 0)
>     return 0;
>   if ((*pte & PTE_U) == 0)
>     return 0;
>   pa = PTE2PA (*pte);
>   return pa;
> }
> ```
>
> `walkaddr` calls `walk(pagetable, va0, 0)` to find the actual physical page table entry (`pte`) for the user’s virtual address. Then, it checks that the `pte` is valid (`PTE_V`) and accessible to user code (`PTE_U`). Here, `walkaddr` checks that the user-supplied virtual address is part of the process’s user address space, so programs cannot trick the kernel into reading other memory. After checking, it extracts the physical address (`pa`) from the `pte` using `pa = PTE2PA (*pte)`.
>
> The return physical address is stored in `pa0` in `copyinstr`.
>
> `walk` will traverse the page table and find the corresponding page table entry. We will skip the details of it for now. However, it's necessary to understand its arguments.
>
> ```C
> // Return the address of the PTE in page table pagetable
> // that corresponds to virtual address va.  If alloc!=0,
> // create any required page-table pages.
> pte_t * walk (pagetable_t pagetable, uint64 va, int alloc);
> ```

In xv6, the kernel’s page table is set up so that every physical address in RAM is mapped at the same virtual address in the kernel’s address space. For example, physical address `0x80000000` is mapped to virtual address `0x80000000` in the kernel.

This means that once copyinstr has the physical address (`pa0`), it can safely copy bytes from `(char *)(pa0 + offset)` to the kernel buffer `dst`. The kernel does not need to switch page tables or do anything special; it can just dereference the pointer and copy the data.

# Chapter 6: Interrupts and device drivers

## Printing the Shell Prompt

The shell prints its prompt with one line in `user/sh.c`:

```C
write(2, "$ ", 2);
```

This writes two bytes: the dollar character (`0x24`) and a space (`0x20`). To see how they reach the screen, we will follow the shell from startup, through the system call and console driver, to the UART and QEMU terminal.

The explanation follows this repository's `net` branch. The main source files are [`user/sh.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/net/xv6-OS/user/sh.c), [`kernel/trap.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/net/xv6-OS/kernel/trap.c), [`kernel/file.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/net/xv6-OS/kernel/file.c), [`kernel/console.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/net/xv6-OS/kernel/console.c), and [`kernel/uart.c`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/net/xv6-OS/kernel/uart.c). In particular, its UART writer uses `tx_busy` and sleeps while waiting for transmit interrupts. Other xv6 versions may use a different buffering scheme. Code snippets below are excerpts; omitted checks and unrelated setup remain in the source.

```mermaid
flowchart TD
    A["Kernel creates the first process"] --> B["First process loads /init"]
    B --> C["init opens the console and starts sh"]
    C --> D["Shell calls write to print dollar and space"]
    D --> E["System call enters the kernel"]
    E --> F["File layer selects the console driver"]
    F --> G["Console driver copies the two bytes"]
    G --> H["UART driver sends each byte"]
    H --> I["QEMU forwards output to the host terminal"]
```

### ONE: Prepare the Console and Interrupts

During boot, `main()` in `kernel/main.c` calls `consoleinit()`. This initializes the UART and connects the console device to its read and write functions:

```C
// kernel/console.c: consoleinit()
uartinit();
devsw[CONSOLE].read = consoleread;
devsw[CONSOLE].write = consolewrite;
```

`devsw` is an array of device-driver entries. `CONSOLE` is the console's major device number, `1`. Each entry contains function pointers:

```C
// kernel/file.h
struct devsw {
  int (*read)(int, uint64, int);
  int (*write)(int, uint64, int);
};

// kernel/file.c
struct devsw devsw[NDEV];
```

Assigning `consolewrite` stores its address. Later, calling `devsw[CONSOLE].write(...)` calls `consolewrite(...)`.

`uartinit()` configures the emulated serial port and enables receive and transmit interrupts:

```C
// kernel/uart.c: uartinit()
WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
```

The kernel also prepares interrupt delivery through the PLIC:

```C
// kernel/plic.c: plicinit()
*(uint32*)(PLIC + UART0_IRQ*4) = 1;

// kernel/plic.c: plicinithart()
*(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
*(uint32*)PLIC_SPRIORITY(hart) = 0;
```

These operations give UART interrupts a nonzero priority, enable them for the hart's supervisor-mode context, and set its notification threshold to zero. `start()` enables supervisor external interrupts in `sie`; the kernel also controls when S-mode interrupts may be taken with `sstatus.SIE`. The UART driver will use these interrupts to resume a writer when the device is ready.

### TWO: Start the First User Program

The kernel's `main()` calls `userinit()` and then enters `scheduler()`. `userinit()` creates the first process and marks it runnable:

```C
// kernel/proc.c: userinit()
p = allocproc();
initproc = p;
p->cwd = namei("/");
p->state = RUNNABLE;
```

`allocproc()` sets the new process's kernel context to begin at `forkret()`:

```C
p->context.ra = (uint64)forkret;
p->context.sp = p->kstack + PGSIZE;
```

When the scheduler first selects this process, it switches to that context. The first invocation of `forkret()` initializes the filesystem and loads `/init`:

```C
// kernel/proc.c: forkret(), inside the first-time block
fsinit(ROOTDEV);
// ...
p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
```

`kexec()` loads the executable and prepares its user page table, stack, and entry address. `forkret()` then uses `prepare_return()` and the trampoline's `userret` code to enter user mode. The executable's `start()` wrapper in `user/ulib.c` calls `main()`, so `/init` begins running.

### THREE: Give the Shell Its Console Descriptors

`/init` first opens the console, creating its device node if necessary:

```C
// user/init.c
if(open("console", O_RDWR) < 0){
  mknod("console", CONSOLE, 0);
  open("console", O_RDWR);
}
dup(0);  // stdout
dup(0);  // stderr
```

`open()` creates a kernel open-file object and returns the lowest unused file descriptor. With no descriptors open initially, the successful console open returns `0`. `O_RDWR` allows both reading and writing.

`dup(0)` installs another reference to the same open-file object in the lowest unused slot. The two calls therefore return `1` and `2` on success. They do not open the console again.

```mermaid
flowchart LR
    A["Descriptor 0: standard input"] --> F["Shared struct file: console"]
    B["Descriptor 1: standard output"] --> F
    C["Descriptor 2: standard error"] --> F
    F --> I["Device inode: major number 1"]
    I --> D["devsw[1]: console driver functions"]
```

A file descriptor indexes the process's `ofile` array. A major device number selects a driver in `devsw`. Here, descriptor `2` and major number `1` have different jobs.

Next, `/init` forks a child and replaces the child's program with the shell:

```C
// user/init.c
printf("init: starting sh\n");
pid = fork();
// ... error handling ...
if(pid == 0){
  exec("sh", argv);
  // Reached only if exec fails.
  printf("init: exec sh failed\n");
  exit(1);
}
```

`fork()` copies the descriptor references into the child. `exec()` loads the shell into that same child process and preserves its open descriptors. The shell therefore inherits the three console descriptors. The parent `/init` waits and starts another shell if this one exits.

### FOUR: Ask to Print Two Bytes

The shell's `main()` ensures descriptors `0`, `1`, and `2` are open, then starts its command loop:

```C
// user/sh.c: main()
while(getcmd(buf, sizeof(buf)) >= 0){
  // Parse and run the command, then wait as needed.
}
```

Before reading a command, `getcmd()` prints the prompt:

```C
// user/sh.c
int
getcmd(char *buf, int nbuf)
{
  write(2, "$ ", 2);
  memset(buf, 0, nbuf);
  gets(buf, nbuf);
  if(buf[0] == 0) // EOF
    return -1;
  return 0;
}
```

In `write(2, "$ ", 2)`, the first `2` selects standard error, `"$ "` supplies the bytes, and the final `2` is their count. The terminating null byte is not sent. Standard error points to the console in this setup, so the prompt reaches the terminal.

### FIVE: Enter the Kernel Through a System Call

The C call places the descriptor, buffer address, and byte count in argument registers `a0`, `a1`, and `a2`. The `write` stub, generated by `user/usys.pl`, supplies the system call number in `a7`:

```asm
write:
  li a7, SYS_write
  ecall
  ret
```

`ecall` traps into supervisor mode at `uservec` in `kernel/trampoline.S`. This assembly code saves user registers in the trapframe, selects the process's kernel stack, switches to the kernel page table, and calls `usertrap()`.

`usertrap()` recognizes an environment call from user mode (`scause == 8`), advances the saved PC past `ecall`, enables interrupts when its saved state is ready, and calls `syscall()`.

The dispatcher selects `sys_write` and saves its result for the user program:

```C
// kernel/syscall.c: syscall(), after validating num
num = p->trapframe->a7;
// ...
p->trapframe->a0 = syscalls[num]();
```

`sys_write()` retrieves the arguments from the saved registers. It resolves descriptor `2` to its `struct file` and passes the request to the file layer:

```C
// kernel/sysfile.c: sys_write()
argaddr(1, &p);
argint(2, &n);
if(argfd(0, 0, &f) < 0)
  return -1;
return filewrite(f, p, n);
```

The buffer address is still a user virtual address. Passing it to the kernel does not automatically copy or translate its contents.

### SIX: Select the Console Driver and Copy the Bytes

`filewrite()` checks write access and sees that this open file has type `FD_DEVICE`. It validates the major number and write function, then dispatches through `devsw`:

```C
// kernel/file.c: filewrite(), device branch
ret = devsw[f->major].write(1, addr, n);
```

For the console, this calls `consolewrite(1, addr, 2)`. The first argument means that the source buffer belongs to user space; it is not a file descriptor.

`consolewrite()` copies the bytes into a small kernel buffer before calling the UART driver:

```C
// kernel/console.c: consolewrite()
char buf[32];
int i = 0;

while(i < n){
  int nn = sizeof(buf);
  if(nn > n - i)
    nn = n - i;
  if(either_copyin(buf, user_src, src+i, nn) == -1)
    break;
  uartwrite(buf, nn);
  i += nn;
}
```

For this prompt, `nn` is `2`. `either_copyin()` calls `copyin()` to translate and check the source through the process's page table. The kernel buffer then contains the dollar character and space, ready for the driver to send.

### SEVEN: Send the Bytes Through the UART

The UART is an emulated serial device. Its Transmit Holding Register (`THR`) accepts a byte for output. These macros in `kernel/uart.c` access its memory-mapped registers:

```C
#define Reg(reg) ((volatile unsigned char *)(UART0 + (reg)))
#define WriteReg(reg, v) (*(Reg(reg)) = (v))
#define THR 0
```

`UART0` is `0x10000000`. A write to `UART0 + THR` reaches the emulated hardware rather than ordinary RAM. `volatile` tells the compiler that these accesses must occur as written; it does not replace locks or hardware memory-ordering rules.

`uartwrite()` sends each byte, sleeping when a previous transmission is still busy:

```C
// kernel/uart.c: uartwrite()
acquire(&tx_lock);

int i = 0;
while(i < n){
  while(tx_busy != 0){
    sleep(&tx_chan, &tx_lock);
  }

  WriteReg(THR, buf[i]);
  i += 1;
  tx_busy = 1;
}

release(&tx_lock);
```

Assuming the UART starts idle, it first accepts `'$'`. Before sending the space, the writer waits until `tx_busy` is cleared. If the UART was already busy from earlier output, it waits before the dollar character too.

`sleep()` releases `tx_lock` while the process waits and reacquires it before returning. The waiting process gives up the CPU so the scheduler can run other work.

### EIGHT: Resume the Writer Through an Interrupt

When the UART can accept more output, it raises a transmit interrupt. The PLIC notifies an eligible CPU. If that CPU was in kernel mode, the trap enters through `kernelvec` and `kerneltrap()`; if it was in user mode, it enters through `uservec` and `usertrap()`. Both paths use `devintr()` to identify external device interrupts.

```mermaid
sequenceDiagram
    participant W as Shell's kernel writer
    participant U as UART
    participant P as PLIC
    participant H as CPU interrupt handler
    W->>U: Write dollar byte to THR
    W->>W: Set tx_busy and sleep before next byte
    U->>P: Request transmit interrupt
    P->>H: Notify eligible CPU
    H->>P: plic_claim()
    P-->>H: UART0_IRQ
    H->>H: uartintr() clears tx_busy and wakes writer
    H->>P: plic_complete(UART0_IRQ)
    Note over W,H: Scheduler later resumes the writer
    W->>U: Write space byte to THR
```

The diagram shows the case where the writer sleeps before the interrupt is handled. If another CPU handles it sooner, the writer may find `tx_busy` already clear and continue without sleeping.

`devintr()` claims the interrupt and calls the UART handler:

```C
// kernel/trap.c: devintr(), external-interrupt branch
int irq = plic_claim();

if(irq == UART0_IRQ){
  uartintr();
}
// ... other device cases ...
if(irq)
  plic_complete(irq);
```

The output part of `uartintr()` acknowledges the UART interrupt, checks whether its output register is ready, and wakes waiting writers:

```C
// kernel/uart.c: uartintr(), output portion
ReadReg(ISR);

acquire(&tx_lock);
if(ReadReg(LSR) & LSR_TX_IDLE){
  tx_busy = 0;
  wakeup(&tx_chan);
}
release(&tx_lock);
```

`wakeup()` makes a sleeping writer runnable; it does not immediately switch to it. Once scheduled, the writer checks `tx_busy` again and sends the next byte. The UART notification and PLIC completion are separate operations: the driver handles the device, while `plic_complete()` allows the PLIC gateway to forward another request for that source.

### NINE: Display the Prompt and Return to the Shell

QEMU emulates the UART and forwards its output to the host terminal in this lab's `-nographic` setup. The terminal displays `$`; the following space advances the cursor by one position. The visible result is a prompt with room to type after it. In this illustration, `|` marks the cursor; it is not a third output byte:

```text
$ |
```

After handing both bytes to the UART, `uartwrite()` returns. It does not wait for the last byte to finish transmitting. The return path is:

```text
uartwrite()
  → consolewrite(): returns 2 on success
  → filewrite()
  → sys_write()
  → syscall(): saves 2 in trapframe->a0
  → usertrap(): prepares the return to user mode
  → userret: restores user state and executes sret
  → write stub: ret
  → getcmd()
```

The remaining space byte may finish transmitting and raise its interrupt while the shell continues. The return value means that the write path accepted the bytes; it is not confirmation that the host terminal has already drawn them.

Finally, `getcmd()` calls `gets()`, which reads from descriptor `0`. With no complete input line available, the shell sleeps in `consoleread()`. UART receive interrupts bring in typed characters; the console driver echoes them and wakes the reader when a line is ready. After the shell handles the command, its loop calls `getcmd()` again and prints the next prompt.

The shell chooses the two prompt characters. The file layer routes the request, the console driver copies the bytes, the UART driver coordinates transmission with interrupts, and QEMU carries the output to the terminal.

# Reference

## RISC-V Base Instruction Format

> **RISC-V BASE INSTRUCTION FORMAT**
>
> ![TenoriMiku](https://github.com/user-attachments/assets/ec05fd0e-819c-4f5e-a4d2-d7a4eb70232a)

In the base RV32I ISA, there are four core instruction formats (R/I/S/U):

![WIKIReferenceEncoding](https://github.com/user-attachments/assets/f7f13c51-35f6-4b31-8710-b58060792023)

All are a fixed 32 bits in length. The base ISA has `IALIGN=32`, meaning that instructions must be aligned on a four-byte boundary in memory.

Register fields, when present, occupy consistent positions across the base formats to simplify decoding. With the compressed C extension, 16-bit and 32-bit instructions can be mixed and instruction alignment becomes two bytes (`IALIGN=16`).

## RISC-V Assembly

> **RISC-V ASSEMBLY**
>
> ![mikufromup](https://github.com/user-attachments/assets/23b9780f-37dc-4c0c-99a8-6f16c3a1ecae)

### Basic Syntax

RISC-V has a very regular and simple instruction format. Most instructions follow this pattern:

`mnemonic destination_register, source_register1, source_register2`

- [mnemonic]: The name of the operation, like `add`, `mul`, or `lw` (load word).

Some instructions use an "immediate" (a constant value encoded directly in the instruction) instead of a second source register:

`mnemonic destination_register, source_register1, immediate`

Example:

```asm
addi a1, a1, 1
```

This is to add immediate value `0x1` to `a1`, and stores the result in `a1`.

### Common RISC-V Instructions

> `rd`: Destination Register

#### Arithmetic

- `addi rd, rs1, imm` - Add immediate
- `addiw` - Add immediate word (32-bit, sign-extend)
- `add`/`sub` - Register arithmetic
- `li rd, imm` - Load immediate (pseudo-instruction)

#### Memory Operations

- `ld rd, offset(rs1)` - Load doubleword (64-bit)
- `lw` - Load word (32-bit)
- `sd rs2, offset(rs1)` - Store doubleword
- `sw` - Store word

#### Control Flow

- `jal rd, target` - Jump and link (save PC+4 to rd)
- `jalr rd, offset(rs1)` - Jump and link register
- `ret` - Return (pseudo for `jalr x0, 0(ra)`)
- `beq`/`bne`/`blt`/`bge` - Conditional branches

> What does "Jump and link" mean?
>
> - Jump: PC ← target address
> - Link: `rd` ← PC + 4 (save return address)
>
> The "link" creates a link back to the calling code by saving where to return to.

### `lui`: Load Upper Immediate

Base RISC-V instructions such as `lui` and `addi` are 32 bits long. The compressed C extension also provides 16-bit encodings, as visible in the disassembly below. For a 32-bit instruction, this creates a problem: how do you load a full 32-bit constant (like a memory address) into a register when the instruction itself is only 32 bits long? There isn't enough space to encode both the operation (e.g., "load this value") and the entire 32-bit value.

To solve this, RISC-V uses a two-step process involving two key instructions: `lui` (load upper immediate) and `addi` (add immediate).

The `lui` instruction is to load a value into the upper 20 bits of a register, and it zeroes out the lower 12 bits. If we execute `lui a0, 0x1`:

```asm
a0 Register:
| 0000 0000 0000 0000 0001 | 0000 0000 0000 |
       (upper 20 bits)         (lower 12 bits)
       \---------------------/ \---------------/
            from immediate          zeroed out
            (0x1)
```

Therefore, `a0` now holds the value of `0x1000`.

## RISC-V Registers

> **RISC-V REGISTERS**
>
> ![Otakunoshinshitsu](https://github.com/user-attachments/assets/e352e092-9c12-4d81-96e4-93e707b3a9e5)

![WIKIReferenceRegisters](https://github.com/user-attachments/assets/e9b48fea-df79-4cee-81d7-b3082f343924)

- a0-a7 (x10-x17): Function arguments & return values
  - a0-a1: Also used for return values
  - Caller-saved (volatile)
- ra (x1): Return address
- sp (x2): Stack pointer (always points to top of stack)
- s0/fp (x8): Frame pointer (saved register, also called s0)
- s1-s11: Saved registers (callee must preserve)
- t0-t6: Temporary registers (caller-saved)
- zero (x0): Hard-wired to 0

Registers saving responsibility:

```
Caller-saved: a0-a7, t0-t6, ra
Callee-saved: s0-s11, sp
```

Summary (text form):

```
reg    | name  | saver  | description
-------+-------+--------+------------
x0     | zero  |        | hardwired zero
x1     | ra    | caller | return address
x2     | sp    | callee | stack pointer
x3     | gp    |        | global pointer
x4     | tp    |        | thread pointer
x5-7   | t0-2  | caller | temporary registers
x8     | s0/fp | callee | saved register / frame pointer
x9     | s1    | callee | saved register
x10-11 | a0-1  | caller | function arguments / return values
x12-17 | a2-7  | caller | function arguments
x18-27 | s2-11 | callee | saved registers
x28-31 | t3-6  | caller | temporary registers
pc     |       |        | program counter
```

## RISC-V Stack Frame

> **RISC-V STACK FRAME**
>
> ![Seihusou](https://github.com/user-attachments/assets/685a6cf8-7686-4a77-af72-7b715727dd83)

A typical RISC-V stack frame grows downward (toward lower addresses):

![WIKIReferenceStackFrame](https://github.com/user-attachments/assets/52262f89-e802-45f8-8f9d-bf71a36d6eb1)

In text form:

```
Stack
                   .
                   .
      +->          .
      |   +-----------------+   |
      |   | return address  |   |
      |   |   previous fp ------+
      |   | saved registers |
      |   | local variables |
      |   |       ...       | <-+
      |   +-----------------+   |
      |   | return address  |   |
      +------ previous fp   |   |
          | saved registers |   |
          | local variables |   |
      +-> |       ...       |   |
      |   +-----------------+   |
      |   | return address  |   |
      |   |   previous fp ------+
      |   | saved registers |
      |   | local variables |
      |   |       ...       | <-+
      |   +-----------------+   |
      |   | return address  |   |
      +------ previous fp   |   |
          | saved registers |   |
          | local variables |   |
  $fp --> |       ...       |   |
          +-----------------+   |
          | return address  |   |
          |   previous fp ------+
          | saved registers |
  $sp --> | local variables |
          +-----------------+
```

For example, consider the following function:

```C
int
g (int x)
{
  return x + 3;
}
```

In its assembly code:

```asm
int
g (int x)
{
   0:	1141                	addi	sp,sp,-16
   2:	e406                	sd	ra,8(sp)
   4:	e022                	sd	s0,0(sp)
   6:	0800                	addi	s0,sp,16
  return x + 3;
}
   8:	250d                	addiw	a0,a0,3
   a:	60a2                	ld	ra,8(sp)
   c:	6402                	ld	s0,0(sp)
   e:	0141                	addi	sp,sp,16
  10:	8082                	ret
```

Prologue (function entry):

```asm
0:  1141        addi sp,sp,-16      # Allocate 16 bytes on stack
2:  e406        sd   ra,8(sp)       # Save return address at sp+8
4:  e022        sd   s0,0(sp)       # Save frame pointer at sp+0
6:  0800        addi s0,sp,16       # Set new frame pointer
```

Epilogue (function exit):

```asm
a:  60a2        ld   ra,8(sp)       # Restore return address
c:  6402        ld   s0,0(sp)       # Restore frame pointer
e:  0141        addi sp,sp,16       # Deallocate stack frame
10: 8082        ret                 # Return (jr ra)
```

## Array of Function Pointers

> **ARRAY OF FUNCTION POINTERS**
>
> ![teachingmiku](https://github.com/user-attachments/assets/99c46fe5-eb5b-407f-8b45-2d183b42474e)

Suppose you have several functions that take an `int` and return an `int`:

```C
int add_one(int x) { return x + 1; }
int square(int x) { return x * x; }
int negate(int x) { return -x; }
```

You can declare an array of function pointers like this:

```C
int (*funcs[])(int) = { add_one, square, negate };
```

Here, `funcs` is an array of pointers to functions that take an `int` and return an `int`.

You can call a function from the array using the index:

```C
int result = funcs[1](5); // Calls square(5), result = 25
```

### Basic Syntax

```C
return_type (*array_name[])(parameter_types) = { func1, func2, ... };
```
