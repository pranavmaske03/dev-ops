# Linux Commands & Fundamentals

A practical Linux reference for learning DevOps. These notes cover navigation, files, searching, pipes, permissions, processes, system resources, and Bash scripting.

> Practise commands in a test directory first. Be careful with commands that delete files or change permissions.

---

## Group A: Moving Around

| Command | What it does |
|---|---|
| `pwd` | Prints the current working directory. |
| `ls -la` | Lists all entries, including hidden files, with detailed information. |
| `cd ~` | Changes to your home directory. |
| `mkdir -p devops/01-linux` | Creates the directory and any missing parent directories. |
| `touch notes.txt` | Creates an empty file, or updates its timestamp if it already exists. |

Useful path symbols:
- `.` — current directory.
- `..` — parent directory.
- `~` — home directory.
- Hidden filenames usually begin with a dot, such as `.bashrc`.

Example:

```bash
pwd
mkdir -p ~/devops/01-linux
cd ~/devops/01-linux
touch notes.txt
ls -la
```

---

## Group B: Working with Files

| Command | What it does |
|---|---|
| `less file.txt` | Opens a file for page-by-page viewing. Press `q` to quit. |
| `head -n 5 file.txt` | Displays the first 5 lines. |
| `tail -n 5 file.txt` | Displays the last 5 lines. |
| `tail -f /var/log/syslog` | Follows a log file as new lines are written. Press `Ctrl+C` to stop. |
| `cp a.txt b.txt` | Copies `a.txt` to `b.txt`. |
| `mv a.txt c.txt` | Moves or renames a file. |
| `rm c.txt` | Deletes a file. It usually does not go to a recycle bin. |

Examples:

```bash
cp notes.txt notes-backup.txt
mv notes-backup.txt backup.txt
head -n 5 notes.txt
tail -n 5 notes.txt
less notes.txt
```

> **Safety:** Check the path and filename before using `rm`. Be especially careful with recursive or force options such as `rm -r` and `rm -f`.

---

## Group C: Searching with `grep`

`grep` searches text and prints lines that match a pattern.

| Command | What it does |
|---|---|
| `grep "error" file.txt` | Finds lines containing the case-sensitive text `error`. |
| `grep -i "error" file.txt` | Searches without distinguishing uppercase and lowercase. |
| `grep -r "password" ~/devops` | Searches recursively through files under the directory. |

Useful options:

| Option | Meaning |
|---|---|
| `-i` | Ignore case. |
| `-r` | Search recursively through directories. |
| `-n` | Show line numbers. |
| `-v` | Show lines that do not match. |
| `-w` | Match a whole word. |

Examples:

```bash
grep "error" file.txt
grep -in "error" /var/log/syslog
grep -r "password" ~/devops
```

---

## Group D: Pipes and Command Chaining

A **pipe** (`|`) connects commands. It sends the standard output of one command to the standard input of the next command.

Think of it as a conveyor belt: one command produces information, and the next command processes it.

```bash
cat /var/log/syslog | grep "error" | tail -n 5
```

This does the following:

1. `cat /var/log/syslog` prints the log file.
2. `grep "error"` keeps lines containing `error`.
3. `tail -n 5` displays the last five matching lines.

A shorter and often more efficient version is:

```bash
grep "error" /var/log/syslog | tail -n 5
```

Another example:

```bash
ps aux | grep "chrome"
```

A pipe is different from `>` which redirects output into a file.

---

## Group E: File Permissions

Linux permissions control which users can read, modify, or execute a file, and which users can access a directory.

### 1. Reading permission output

Run:

```bash
ls -l
```

Example permission string:

```text
-rwxr-xr--
```

It has 10 characters:

```text
-  rwx  r-x  r--
|   |    |    |
|   |    |    +-- Others
|   |    +------- Group
|   +------------ Owner (user)
+---------------- File type
```

| Positions | Part | Meaning |
|---|---|---|
| 1 | File type | `-` regular file, `d` directory, `l` symbolic link |
| 2–4 | Owner | Permissions for the file's owner |
| 5–7 | Group | Permissions for users in the file's group |
| 8–10 | Others | Permissions for everyone else |

### 2. Permission symbols

| Symbol | Permission | Meaning for a regular file |
|---|---|---|
| `r` | Read | View file contents. |
| `w` | Write | Modify file contents. |
| `x` | Execute | Run the file as a program or script. |
| `-` | None | That permission is not granted. |

For `-rwxr-xr--`:
- **Owner (`rwx`):** can read, write, and execute.
- **Group (`r-x`):** can read and execute, but cannot write.
- **Others (`r--`):** can only read.

The first character is the file type, not a permission.

### 3. Changing permissions with `chmod`

`chmod` means **change mode**. It changes file or directory permissions.

Add execute permission:

```bash
chmod +x script.sh
```

This adds execute permission for the owner, group, and others, subject to existing permissions and system rules. You can then run the script like this:

```bash
./script.sh
```

### 4. Numeric permissions

Numeric permissions use these values:

| Permission | Value |
|---|---:|
| Read (`r`) | 4 |
| Write (`w`) | 2 |
| Execute (`x`) | 1 |
| No permission (`-`) | 0 |

Add the values to get each category's permission number:

- `7` = 4 + 2 + 1 = `rwx`
- `6` = 4 + 2 = `rw-`
- `5` = 4 + 1 = `r-x`
- `4` = `r--`
- `0` = `---`

The three digits represent **owner, group, others**, in that order.

| Command | Result | Meaning |
|---|---|---|
| `chmod 755 file` | `rwxr-xr-x` | Owner has all permissions; group and others can read and execute. |
| `chmod 700 file` | `rwx------` | Only owner has permissions. |
| `chmod 644 file` | `rw-r--r--` | Owner can read/write; group and others can read. |
| `chmod 600 file` | `rw-------` | Only owner can read/write. |
| `chmod 400 file` | `r--------` | Only owner can read. |
| `chmod 777 file` | `rwxrwxrwx` | Everyone has all permissions; generally avoid this unless required. |

Example: `chmod 600 secret.txt`

```bash
chmod 600 secret.txt
```

- First digit `6`: owner gets read + write.
- Second digit `0`: group gets no permissions.
- Third digit `0`: others get no permissions.

Result:

```text
-rw-------
```

### 5. Permissions are not encryption

If you own a PDF and run:

```bash
chmod 600 document.pdf
```

you can still open it. Your PDF viewer runs as your user, and the owner has read permission. Other ordinary users generally cannot read it through normal file-permission checks.

However:
- `chmod 600` restricts access through normal Linux permission checks; it does not encrypt the file.
- It does not protect the file from someone who can access your account.
- The root administrator can generally bypass ordinary file permissions.
- A separate copy of the file is not protected by the original file's permissions.

### 6. Practise permissions

```bash
touch practice.txt
ls -l practice.txt

chmod 600 practice.txt
ls -l practice.txt

chmod 644 practice.txt
ls -l practice.txt

chmod 755 practice.txt
ls -l practice.txt
```

Observe how the permission string changes.

> **Directory note:** For directories, `r` allows listing names, `w` allows creating/removing entries (usually together with `x`), and `x` allows entering/traversing the directory.

---

## Group F: Processes and System Resources

A **process** is a running instance of a program. Linux assigns each process a process ID (PID).

| Command | What it does |
|---|---|
| `ps aux` | Lists processes with details. |
| `top` | Shows a live, interactive process and resource view. Press `q` to quit. |
| `df -h` | Shows filesystem disk space in human-readable units. |
| `free -h` | Shows RAM and swap usage in human-readable units. |
| `uptime` | Shows current time, uptime, logged-in users, and load averages. |
| `nproc` | Shows the number of processing units available to the process. |
| `kill 1234` | Sends the default `SIGTERM` signal to process 1234, requesting it to stop. |

### 1. Understanding `uptime`

Example:

```text
09:51:19 up 3 days, 18:28, 1 user, load average: 0.20, 0.32, 0.37
```

| Part | Meaning |
|---|---|
| `09:51:19` | Current system time. |
| `up 3 days, 18:28` | Time since the system booted. |
| `1 user` | Number of logged-in user sessions. |
| `0.20` | Average system load over 1 minute. |
| `0.32` | Average system load over 5 minutes. |
| `0.37` | Average system load over 15 minutes. |

**Load average is not a CPU percentage.** It represents the average number of tasks running or waiting for CPU time, along with tasks in certain uninterruptible states (often waiting for I/O).

Interpret load in relation to the number of logical CPUs. A load of 4 means something different on a 4-CPU system than on a 16-CPU system.

Check boot time with:

```bash
who -b
```

### 2. Understanding `free -h`

Example:

```text
               total   used   free   shared  buff/cache  available
Mem:            7.6Gi  4.3Gi  1.4Gi  595Mi   2.8Gi       3.3Gi
Swap:           4.0Gi  297Mi  3.7Gi
```

| Column | Meaning |
|---|---|
| `total` | Usable memory total. |
| `used` | Memory currently used, as calculated by `free`. |
| `free` | Completely unused memory. |
| `shared` | Memory mainly used by shared memory filesystems such as `tmpfs`. |
| `buff/cache` | Memory used for buffers and filesystem cache. |
| `available` | Estimate of memory available for new applications without swapping. |

**Free vs available:** Linux uses spare RAM for caching. Much of that cache can be reclaimed when applications need memory. Therefore, `available` is often more useful than `free` when judging memory pressure.

**Swap** is disk space used as backing storage for memory pages. It is much slower than RAM. Some swap usage alone does not necessarily mean the system is in trouble.

### 3. Understanding `top`

Run:

```bash
top
```

The header provides a live summary:
- `Tasks`: process/task counts and states.
- `%Cpu(s)`: CPU time breakdown.
- `MiB Mem`: memory summary.
- `MiB Swap`: swap summary.

Common CPU fields:

| Field | Meaning |
|---|---|
| `us` | Time running user-space applications. |
| `sy` | Time running kernel/system code. |
| `ni` | Time running niced user processes. |
| `id` | Idle CPU time. |
| `wa` | Time waiting for I/O. |
| `hi` | Hardware interrupt time. |
| `si` | Software interrupt time. |
| `st` | Time stolen by a hypervisor in a virtualized environment. |

Common process columns:

| Column | Meaning |
|---|---|
| `PID` | Process ID. |
| `USER` | Process owner. |
| `PR` | Scheduling priority. |
| `NI` | Nice value. |
| `VIRT` | Virtual memory size. |
| `RES` | Resident physical memory. |
| `SHR` | Shared resident memory. |
| `S` | Process state. |
| `%CPU` | CPU usage. |
| `%MEM` | Percentage of physical memory used. |
| `TIME+` | Accumulated CPU time. |
| `COMMAND` | Command/process name. |

**VIRT vs RES:** `VIRT` is the process's virtual address-space size; it is not the amount of physical RAM being used. `RES` is the resident memory currently in RAM.

### 4. Finding resource-heavy processes

```bash
# List processes
ps aux

# Sort by memory usage, highest first
ps aux --sort=-%mem

# Sort by CPU usage, highest first
ps aux --sort=-%cpu

# Find a process by name
ps aux | grep "chrome"
```

### 5. Stopping a process

```bash
kill 1234
```

This sends `SIGTERM` to PID `1234`, asking the process to terminate gracefully.

If a process does not stop, `kill -9 1234` sends `SIGKILL`, which forces termination. Use it only when necessary because the process cannot clean up or handle the signal.

### 6. Real-world DevOps troubleshooting

**Scenario:** A server becomes slow at 2 a.m.

A useful first investigation is:

```bash
uptime
free -h
df -h
top
```

Check:
1. `uptime`: Is the system load unusually high for the number of CPUs?
2. `free -h`: Is available memory low, or is the system relying heavily on swap?
3. `df -h`: Is a filesystem nearly full?
4. `top`: Which processes are consuming CPU or memory?

This is a basic manual troubleshooting workflow. A monitoring system can later collect these metrics and alert you when they cross appropriate thresholds.

---

## Group G: Bash Scripting Basics

Bash is a command-line shell. A Bash script is a file containing commands that Bash executes in sequence.

### 1. Your first script

Create a file:

```bash
touch hello.sh
```

Add this content:

```bash
#!/bin/bash

NAME="DevOps"
echo "Hello, $NAME"

if [ 5 -gt 3 ]; then
  echo "5 is bigger"
fi
```

### 2. Understanding the script

| Part | Meaning |
|---|---|
| `#!/bin/bash` | Shebang: tells the system to use Bash to run the script. |
| `NAME="DevOps"` | Creates a variable named `NAME`. |
| `echo` | Prints text to the terminal. |
| `$NAME` | Expands the variable's value. |
| `if` | Starts a conditional statement. |
| `[ 5 -gt 3 ]` | Tests whether 5 is greater than 3. |
| `then` | Begins the commands to run if the condition is true. |
| `fi` | Ends the `if` statement. |

Common numeric comparison operators:

| Operator | Meaning |
|---|---|
| `-eq` | Equal to |
| `-ne` | Not equal to |
| `-gt` | Greater than |
| `-ge` | Greater than or equal to |
| `-lt` | Less than |
| `-le` | Less than or equal to |

### 3. Run the script

Run it through Bash:

```bash
bash hello.sh
```

Or make it executable and run it directly:

```bash
chmod +x hello.sh
./hello.sh
```

Expected output:

```text
Hello, DevOps
5 is bigger
```

### 4. Variable reminder

Do not put spaces around `=` when assigning a variable:

```bash
NAME="DevOps"   # correct
```

This is not a valid variable assignment:

```bash
NAME = "DevOps" # incorrect
```

---

## Quick Reference: Commands to Remember

| Goal | Command |
|---|---|
| Current directory | `pwd` |
| List all files with details | `ls -la` |
| Go to home directory | `cd ~` |
| Create directories | `mkdir -p path/to/dir` |
| Create a file | `touch file.txt` |
| Read a large file | `less file.txt` |
| First 5 lines | `head -n 5 file.txt` |
| Last 5 lines | `tail -n 5 file.txt` |
| Follow a log | `tail -f file.log` |
| Copy a file | `cp source destination` |
| Move/rename a file | `mv source destination` |
| Delete a file | `rm file.txt` |
| Search text | `grep "pattern" file.txt` |
| Search recursively | `grep -r "pattern" directory/` |
| Show permissions | `ls -l` |
| Change permissions | `chmod 600 file.txt` |
| List processes | `ps aux` |
| Live process monitor | `top` |
| Disk usage | `df -h` |
| Memory usage | `free -h` |
| System uptime/load | `uptime` |
| Available processing units | `nproc` |
| Request process termination | `kill PID` |
| Run a Bash script | `bash script.sh` |

---

## Practice Checklist

- [ ] Navigate directories using `pwd`, `ls`, and `cd`.
- [ ] Create directories and files using `mkdir` and `touch`.
- [ ] View files using `less`, `head`, and `tail`.
- [ ] Copy, rename, and delete practice files.
- [ ] Search for text using `grep`.
- [ ] Connect commands using pipes (`|`).
- [ ] Read permission strings using `ls -l`.
- [ ] Practise `chmod +x`, `chmod 600`, and `chmod 755`.
- [ ] Inspect processes using `ps aux` and `top`.
- [ ] Check disk, memory, and uptime using `df`, `free`, and `uptime`.
- [ ] Write and execute a basic Bash script.

**Learning tip:** Don't try to memorize every command in one sitting. Run each command, inspect its output, and understand what changed. Practical repetition is what makes Linux comfortable.
