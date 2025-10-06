# Preface

This wiki describes the implementation procedure of the lab assignments, also provides some further exploration for something interesting. You can access the original lab page [here](https://pdos.csail.mit.edu/6.1810/2025).

The document links directly to the actual code of xv6. Make sure you are in the correct branch when checking the code.

# Table of Contents

- [Lab: System Call](#labsyscall)

    -- [Sandbox a command](#labsyscallSandboxACommand)


<a name='labsyscall'/>

# Lab: System Call

<a name='labsyscallSandboxACommand'/>

> **SANDBOX A COMMAND**
> 
> Ramen is god!!
> 
> ![ramenhokuto](https://github.com/user-attachments/assets/58f505bf-1bd7-4e16-bad4-d809a00f8914)
> Location: ラーメン北斗（吹田本店）〒565-0862 大阪府吹田市津雲台７丁目１

## Sandbox a Command
> ORIGINAL INSTRUCTIONS
> 
> In this assignment you will "sandbox" a process to restrict the system calls it can make. For example, one might sandbox a process to disallow opening files. You'll create a new `interpose` system call that will specify which system calls the kernel should reject from the calling process. `interpose` should take two arguments: an integer mask and a path. The mask's bits specify which system calls to reject. The second argument you will use in the next assignment and in this assignment it is always `"-"`. For example, in order for a process to prevent itself from using the open system call, it should call `interpose(1 << SYS_open, "-")`, where `SYS_open` is a syscall number from `kernel/syscall.h`. Your implementation should cause the mask to be inherited by children of fork, so that children inherit the parent's restrictions.
> 
> We've provided you with a `user/sandbox.c` user program that forks, calls `interpose()` in the child, and then execs a program in the child. When you're done implementing `interpose()`, you should see output like this:
> 
> ```shell
> $ sandbox 32768 - cat README
> cat: cannot open README
> $  
> ```
> 
> In this example, cat README is the command being sandboxed. 32768 is the mask of system calls to reject; in this example it is 1<<SYS_open. If your solution is correct, you should see "cat: cannot open README".
> 
> Your solution gets full points, if you pass the tests in grade-lab-syscall sandbox_mask:
> 
> ```shell
> $ ./grade-lab-syscall sandbox_mask
> == Test sandbox_mask == sandbox_mask: OK (1.5s) 
> ```
> 
> Some hints:
> 
> Add `$U/_sandbox` to `UPROGS` in `Makefile`
> 
> Run `make qemu` and you will see that the compiler cannot compile `user/sandbox.c`, because the user-space stubs for the interpose system call don't exist yet: add a prototype for interpose to `user/user.h`, a stub to `user/usys.pl`, and a syscall number to `kernel/syscall.h`. The `Makefile` invokes the perl script `user/usys.pl`, which produces `user/usys.S`, the actual system call stubs, which use the RISC-V `ecall` instruction to transition to the kernel. Once you fix the compilation issues, run `sandbox 32768 - cat README` in the xv6 shell; it will fail because you haven't implemented the system call in the kernel yet.
> 
> Add a `sys_interpose()` function in `kernel/sysproc.c` that implements the new system call by recording the mask argument in a new field in the `proc` structure (see `kernel/proc.h`). The functions to retrieve system call arguments from user space are in `kernel/syscall.c`, and you can see examples of their use in `kernel/sysproc.c`. Add your new `sys_interpose` to the `syscalls` array in `kernel/syscall.c`.
> 
> Modify `kfork()` (see `kernel/proc.c`) to copy the mask from the parent to the child process.
> 
> Modify the `syscall()` function in `kernel/syscall.c` to check if the system call must be rejected.


Our goal is to prevent a process and its child process from executing the certain system call when running `interpose(<mask>, <"-">)`.

- `mask` is `1 << SYS_systemcall`.

> Left shift is always logical (filled with zeroes). Right shift can be arithmetic or logical, depending on the signedness of the value.

Note that the `mask` is a bit mask, instead of a system call number. For example, `mask == (1 << SYS_open) || (1 << SYS_read)` will prevent both system call `open` and `read` from executing.

### Prepare the `proc`

We first need to add a new field in the `struct proc` to indicate masked system calls. It should be a `uint32` value.

```C
// Per-process state
struct proc
{
  struct spinlock lock;
  /* Existing code ... */
  uint32 maskedSyscall; // system call bit mask
};
```

### Prepare the Compilation

When the user program call `interpose()`, the program goes into stub to transfer to kernel. We should modify `Makefile` to include `sandbox` in compilation:

```makefile
UPROGS=\
	$U/_cat\
    # Existing code ...
	$U/_sandbox
```

Add declaration in `user.h`:

```C
// system calls
int fork (void);
/* Existing code ... */
int interpose (int, char *);
```

Add an entry in `usys.pl`:

```perl
# Existing code ...
entry("getpid");
entry("sbrk");
entry("pause");
entry("uptime");
entry("freemem");
entry("interpose");
```

Add a new system call number in `systemcall.h`:

```C
/* Existing code ... */
#define SYS_close 21
#define SYS_freemem 22
#define SYS_interpose 23
```

### Implement the System Call

Implement the function `sys_interpose(void)` in `sysproc.c`:

```C
uint64
sys_interpose (void)
{
  struct proc *p = myproc ();
  int mask;

  argint (0, &mask);

  p->maskedSyscall = mask;
  return 0;
}
```

The function first acquires the argument `mask`, and then records it into the process's state.

### Modify `kfork` in `/kernel/proc.c` to Enable Child Process Heritage

```C
// Create a new process, copying the parent.
// Sets up child kernel stack to return as if from fork() system call.
int
kfork(void)
{
  int i, pid;
  struct proc *np;
  struct proc *p = myproc();

  /* Existing code ... */

  // copy saved user registers.
  *(np->trapframe) = *(p->trapframe);

  // copy masked system call to run
  np->maskedSyscall = p->maskedSyscall;

  /* Existing code ... */

```

The new line enables the child process to hold the same masked system call number as the parent process.

### Add a Validation in `syscall.c`

The stub (assembly generated by `usys.pl`) will call `ecall` with system call number stored in `a7`, and then the program jumps to the `syscall(void)` in `/kernel/syscall.c` to proceed.

`syscall(void)` acquire the system call number in `a7` first, and then use the distribution table `syscalls[]` to navigate to the correct system call.

We should add the `sys_interpose` in the table too:

```C
// An array mapping syscall numbers from syscall.h
// to the function that handles the system call.
static uint64 (*syscalls[]) (void) = {
  [SYS_fork] sys_fork,           [SYS_exit] sys_exit,
  /* Existing code ... */
  [SYS_interpose] sys_interpose,
};
```

We should add a validation after this process. So that if a process interpose `interpose()` itself, the mask number of `interpose` will be written to the process first, and then the validation can prevent it from executing.

```C
void
syscall (void)
{
  int num;
  struct proc *p = myproc ();

  num = p->trapframe->a7;

  if (num > 0 && num < NELEM (syscalls) && syscalls[num])
    {
      // Check if the requesting system call is masked.
      if (((p->maskedSyscall >> num) & 1) == 1)
        {
          p->trapframe->a0 = -1;
          return;
        }
    /* Existing code ... */
```

Note that we set `p->trapframe->a0` to `-1` in order to return an error message instead of call `return -1` directly. That's because every system call is invoked by the trap handler `usertrap()` in `/kernel/trap.c`. For more details, check the [Systemcall Procedure in wiki page xv6 book](https://github.com/oraoraoraaa/MIT6.1810-Lab/wiki/xv6-Book#chapter2SystemcallProcedure).

And after the trap handler calling `syscall()`, it will run its own `prepare_return()`, which will read register values that `syscall()` written into when returning. And register `a0` records return value, setting it to `-1` indicates error.