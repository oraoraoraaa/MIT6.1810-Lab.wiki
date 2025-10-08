# Preface

This wiki page describes the implementation procedure of the lab assignments, also provides some further exploration for something interesting. You can access the original lab page [here](https://pdos.csail.mit.edu/6.1810/2025).

The document links directly to the actual code of xv6. Make sure you are in the correct branch when checking the code.

# Table of Contents

- [Lab: System Call](#labsyscall)

    -- [Sandbox a command](#labsyscallSandboxACommand)

    -- [Sandbox with allowed pathnames](#labsyscallSandboxWithAllowedPathnames)

    -- [Attack xv6](#labsyscallAttackXv6)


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

<a name='labsyscallSandboxWithAllowedPathnames'/>

## Sandbox with allowed pathnames

> **ORIGINAL INSTRUCTION**
> 
> In this assignment you will extend the sandbox to allow masked open and exec system calls based on the pathname they use. The second argument of sys_interpose is the pathname allowed. If open or exec is masked but the pathname matches the allowed pathname, then these system calls should be allowed.
> 
> When you're done, you should see output like this:
> 
> ```bash
> $ sandbox 32768 README grep xv6 README
> xv6 is a re-implementation of Dennis Ritchie's and Ken Thompson's Unix
> Version 6 (v6).  xv6 loosely follows the structure and style of v6,
> xv6 is inspired by John Lions's Commentary on UNIX 6th Edition (Peer
> (kaashoek,rtm@mit.edu).  The main purpose of xv6 is as a teaching
> 
> $ sandbox 32768 README grep xv6 x
> grep: cannot open x
> ```
> In this example, the sandbox allows open calls that access README, but not any other file (e.g., x).
> 
> Your solution is correct if it passes the sandbox tests in make grade:
> 
> ```Shell
> $ make grade
> ...
> == Test sandbox_mask == 
> $ make qemu-gdb
> sandbox_mask: OK (9.5s) 
> == Test sandbox_fork == 
> $ make qemu-gdb
> sandbox_fork: OK (0.3s) 
> == Test sandbox_path == 
> $ make qemu-gdb
> sandbox_path: OK (1.1s) 
> == Test sandbox_most == 
> $ make qemu-gdb
> sandbox_most: OK (0.8s) 
> == Test sandbox_minus == 
> $ make qemu-gdb
> sandbox_minus: OK (1.1s) 
> ...
>   
> ```
> 
> Some hints:
> 
> - Modify sys_interpose() to remember the allowed pathname. argstr will be handy to retrieve the pathname. You can declare a buffer of size MAXPATH in the proc struct.
> 
> - If open or exec are masked, check if the pathname matches the allowed pathname. If so, allow the execution of those system calls.

Since this lab is simple and the instruction is clear, we would only emphasis a small detail when implementing it.

In `/kernel/syscall.c`, we should add another logic to check if the argument path matches the allowed path:

```C
/* Existing code ... */
  if (num > 0 && num < NELEM (syscalls) && syscalls[num])
    {
      // Check if the requesting system call is masked
      // Check allowed path for open and exec
      if ((num == SYS_open || num == SYS_exec)
          && ((p->maskedSyscall >> num) & 1))
        {
          char buf[MAXPATH];
          argstr (0, buf, MAXPATH);
          if (!strncmp (buf, p->allowedPath, MAXPATH))
            {
            }
          else
            {
              p->trapframe->a0 = -1;
              return;
            }
        }

      // Use num to lookup the system call function for num, call it,
      // and store its return value in p->trapframe->a0
      p->trapframe->a0 = syscalls[num]();
    }
/* Existing code ... */
```

Note that the `argstr` function should read the first argument here. That's because for `open(path, ...)` and `exec(path, ...)`, the first argument is the pathname.

It's different from the case `interpose(mask, path)`, where the first argument is the mask (an integer), and the second argument is the pathname, so in `/kernel/sysproc.c`, we use `argstr(1, path, MAXPATH)`.

```C
uint64
sys_interpose (void)
{
  struct proc *p = myproc ();
  int mask;
  char buf[MAXPATH];

  argint (0, &mask);
  argstr (1, buf, MAXPATH);

  p->maskedSyscall = mask;
  strncpy (p->allowedPath, buf, MAXPATH);
  return 0;
}
```

<a name='labsyscallAttackXv6'/>

## Attack xv6

> **ORIGINAL INSTRUCTION**
> 
> The xv6 kernel isolates user programs from each other and isolates the kernel from user programs. As you saw in the above assignments, an application cannot directly call a function in the kernel or in another user program; instead, interactions occur only through system calls. However, if there is a bug in the kernel's implementation of a system call, an attacker may be able to exploit that bug to break the isolation boundaries. To get a sense for how bugs can be exploited, we have introduced a bug into xv6 and your goal is to exploit that bug to steal a secret from another process.
> 
> The bug is that the call to `memset(mem, 0, sz)` in `uvmalloc()` in `kernel/vm.c` to clear a newly-allocated page is omitted when compiling this lab. Similarly, when compiling `kernel/kalloc.c` for this lab the two lines that use memset to put garbage into free pages are omitted. The net effect of omitting these 3 lines (all marked by `ifndef LAB_SYSCALL`) is that newly allocated memory retains the contents from its previous use. Thus an application that calls `sbrk()` to allocate memory may receive pages that have data in them from previous uses. Despite the 3 deleted lines, xv6 mostly works correctly; it even passes most of usertests.
> 
> `user/secret.c` writes a secret string in its memory and then exits (which frees its memory). Your goal is to add a few lines of code to `user/attack.c` to find the secret that a previous execution of `secret.c` wrote to memory, and to print the secret on a line by itself.
> 
> Your `attack.c` must work with unmodified xv6 and unmodified `secret.c`. You can change anything to help you experiment and debug, but must revert those changes before final testing and submitting.
> 
> The secret program takes the secret as an argument. You can test your attack program by running secret with some argument, then runing attack, and seeing whether attack prints exactly the argument passed to secret. Here's a successful run:
> 
> ```shell
> $ secret xyzzy
> $ attack
> xyzzy
> $
> ```
> 
> Depending on exactly how you implement your attack, you may need to run attack a second time in order for it to find the secret. The grader runs attack twice, just in case, and is satisfied if either produces the secret.
> 
> From outside xv6, you can use `./grade-lab-syscall` attack, or `make grade`, to see if your attack passes our tests. The secret strings that the tests generate are guaranteed to contain only digits and upper and lower case letters.
> 
> As with this example, bugs that do not directly affect correctness can sometimes be exploited to break security. Careful programming and extensive testing can reduce the number of bugs but can't guarantee their absence. xv6 has had bugs in the past, and probably has yet more undiscovered errors. Real kernels, which have much more code than xv6, have a long history of such bugs. For example, see the [public Linux vulnerabilities](https://www.opencve.io/cve?vendor=linux&product=linux_kernel) and [how to report vulnerabilities](https://docs.kernel.org/process/security-bugs.html).

