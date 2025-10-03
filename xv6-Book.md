# Preface

This wiki digs to deeper details of the [`xv6 book`](https://github.com/oraoraoraaa/MIT6.1810-Lab/blob/util/Reference/book-riscv-rev5.pdf).

The document will try to explore and explain the original `xv6-OS` code in great detail, to fully understand the way `xv6-OS` is running.



# Table of Contents
- [Chapter 2](#chapter2) 

    -- [Boot Sequence](#chapter2BootSequence)

- [Reference](#reference) 

    -- [RISC-V assembly](#referenceRISCVAssembly)


<a name='chapter2'/>

# Chapter 2: Operating System Organization

<a name='chapter2BootSequence'/>


> **BOOT SEQUENCE**
> 
> Isn't it just amazing to see how the electrons become interactive?
> 
> ![teachingmiku](https://github.com/user-attachments/assets/99c46fe5-eb5b-407f-8b45-2d183b42474e)

## Boot Sequence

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

> Go to [reference for RISC-V instructions](#referenceRISCVAssembly) if you are not familiar with the RISC-V assembly syntax.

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

`medeleg` (Machine Exception Delegation) and `mideleg` (Machine Interrupt Delegation) are registers that control this. Writing `0xffff` (all bits set to 1) to them tells the hardware: "Don't bother me in M-mode. If any interrupt or exception occurs, forward it directly to the handler in S-mode."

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

The `main()` function is the heart of the xv6 kernel initialization.  However, they behave differently based on their ID. The logic is split to ensure that global kernel systems are initialized only once, while per-CPU systems are initialized on every core. This is managed by checking `cpuid()`, which returns the current core's ID.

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
- `procinit()`: Initializes the process table. It allocates memory for an array of `struct proc`, which will hold the state of every process in the system.
- `trapinit()` and `trapinithart()`: These set up the trap handling mechanism. Traps include system calls, illegal instructions, and device interrupts. `trapinit` does global setup, and `trapinithart` installs the kernel's trap handler for this specific CPU by writing its address to the `stvec` register.

- `plicinit()` and `plicinithart()`: These initialize the Platform-Level Interrupt Controller (PLIC). The PLIC is responsible for routing interrupts from external devices (like the disk) to the CPU cores. `plicinit` sets up the PLIC itself, and `plicinithart` enables this specific CPU to receive those interrupts.
- `binit()`, `iinit()`, `fileinit()`: These initialize the file system layers: the buffer cache (for disk blocks), the inode table, and the open file table.
- `virtio_disk_init()`: Initializes the driver for the emulated hard disk, making it ready for read/write operations.
- `userinit()`: Creates the very first user-space process. This function sets up a process that will run a small program (usually `/init` or `/sh`), which is responsible for starting the user-level shell and other programs. This is the moment the kernel transitions from being a standalone program to a host for user processes.
- `__sync_synchronize(); started = 1;`: Finally, after all global systems are ready, the boot CPU sets the started flag to 1. The `__sync_synchronize()` is a memory barrier that ensures this write is visible to all other CPUs immediately.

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


<a name='reference'/>

# Reference

<a name='referenceRISCVAssembly'/>

> **RISC-V ASSEMBLY**
> 
> You need to down to the assembly if you are serious...
> 
> ![mikufromup](https://github.com/user-attachments/assets/23b9780f-37dc-4c0c-99a8-6f16c3a1ecae)

## RISC-V assembly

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

### Loading a 32-bit Value

RISC-V instructions are all fixed at 32 bits in length. This creates a problem: how do you load a full 32-bit constant (like a memory address) into a register when the instruction itself is only 32 bits long? There isn't enough space to encode both the operation (e.g., "load this value") and the entire 32-bit value.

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