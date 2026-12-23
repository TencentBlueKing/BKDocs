# Host Metrics Reference

`bkmonitorbeat` collects built-in operating system metrics. When comparing values between monitoring tools, check the units, sampling intervals, and calculation methods for the relevant operating system.

## CPU

### CPU Overview

| CPU Metrics | Meaning |
| :----- | :----- |
| user | user mode time |
| nice | User mode time (low priority, nice>0) |
| system | kernel time |
| idle | idle time |
| iowait | I/O waiting time |
| irq | hard interrupt |
| softirq | softirq |
| steal | Time spent running in other virtualized environments |

- Metric: Total CPU usage
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.usage
   - Meaning: Current consumed CPU percentage
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - busy = user + nice+ sys + irq + softirq + steal
         - total = busy + idle + iowait
         - Total CPU usage = delta(busy) / delta(total) * 100
   - Windows collection method:
         - Call Win32 API `GetSystemTimes` to get idle, user, system
         - busy = user + system
         - total = idle + user + system
         - Total CPU usage = delta(busy) / delta(total) * 100

- Metric: CPU idle rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.idle
   - Meaning: Current idle CPU percentage
   - Linux collection method:
     - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
     - total = user + nice + sys + idle + irq + softirq + steal + iowait
     -CPU idle rate = delta(idle) / delta(total) * 100
   - Windows collection method:
     - Call Win32 API `GetSystemTimes` to get idle, user, system
     - total = idle + user + system
     -CPU idle rate = delta(idle) / delta(total) * 100

- Metric: Proportion of time waiting for IO
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.iowait
   - Meaning: Percentage of CPU waiting for IO
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - The proportion of time waiting for IO = delta(iowait) / detal(total) * 100
   - Windows collection method: N/A

- Metric: CPU virtual machine time proportion
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.stolen
   - Meaning: The proportion of CPU time allocated to the virtual machine
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         -CPU virtual machine time ratio = deltal(steal) / detal(total) * 100
   - Windows collection method: N/A

- Metric: CPU system usage
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.system
   - Meaning: The proportion of time the CPU is running system programs
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - CPU system usage = deltal(sys) / detal(total) * 100
   - Windows collection method:
         - Call Win32 API `GetSystemTimes` to get idle, user, system
         - total = idle + user + system
         - CPU system usage = delta(system) / delta(total) * 100

- Metric: CPU user usage
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.user
   - Meaning: The proportion of time the CPU is running in the user program
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         -CPU user usage = deltal(user) / detal(total) * 100
   - Windows collection method:
         - Call Win32 API `GetSystemTimes` to get idle, user, system
         - total = idle + user + system
         -CPU user usage = delta(user) / delta(total) * 100

- Metric: CPU core virtual machine occupancy rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.guest
   - Meaning: The proportion of CPU cores running on the virtual machine
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - CPU core virtual machine occupancy = deltal(guest + guestnice) / detal(total) * 100
   - Windows collection method: N/A

- Metric: CPU hard interrupt usage
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.interrupt
   - Meaning: The proportion of time the CPU spends on hard interrupts
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         -CPU hard interrupt usage = deltal(irq) / detal(total) * 100
   - Windows collection method: N/A

- Metric: CPU soft interrupt occupancy rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.softirq
   - Meaning: The proportion of time the CPU spends on soft interrupts
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         -CPU softirq usage = deltal(softirq) / detal(total) * 100
   - Windows collection method: N/A

- Metric: CPU low-priority program occupancy rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_summary.nice
   - Meaning: The proportion of CPU that low-priority programs execute in user mode
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - CPU low-priority program occupancy = deltal(nice) / detal(total) * 100
   - Windows collection method: N/A
### CPU single core

- Metric: Single-core CPU usage
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.usage
   - Meaning: Current single-core CPU usage percentage
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - busy = user + nice + sys + irq + softirq + steal
         - total = busy + idle + iowait
         - Single-core CPU usage = delta(busy) / delta(total) * 100
   - Windows collection method:
         - Call Win32 API `GetSystemTimes` to get idle, user, system
         - total = idle + user + system
         - busy = user + system
         - Single-core CPU usage = delta(busy) / delta(total) * 100

- Metric: Single-core CPU idle rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.idle
   - Meaning: Current single-core CPU idle rate percentage
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU idle rate = delta(idle) / delta(total) * 100
   - Windows collection method:
         - Call Win32 API `GetSystemTimes` to get idle, user, system
         - total = idle + user + system
         - Single-core CPU idle rate = delta(idle) / delta(total) * 100

- Metric: The proportion of time a single-core CPU waits for IO
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.iowait
   - Meaning: Percentage of single-core CPU waiting for IO
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - The proportion of time a single-core CPU waits for IO = delta(iowait) / detal(total) * 100
   - Windows collection method: N/A

- Metric: Single-core CPU virtual machine time proportion
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.stolen
   - Meaning: The proportion of time allocated by a single-core CPU to the virtual machine
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU virtual machine time ratio = deltal(steal) / detal(total) * 100
   - Windows collection method: N/A

- Metric: Single-core CPU system usage
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.system
   - Meaning: The proportion of time a single-core CPU runs system programs
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU system usage = deltal(sys) / detal(total) * 100
   - Windows collection method:
         - Call Win32 API `GetSystemTimes` to get idle, user, system
         - total = idle + user + system
         - Single-core CPU system usage = delta(system) / delta(total) * 100

- Metric: Single-core CPU user occupancy rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.user
   - Meaning: The proportion of time a single-core CPU runs in user programs
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU user usage = deltal(user) / detal(total) * 100
   - Windows collection method:
         - Call Win32 API `GetSystemTimes` to get idle, user, system
         - total = idle + user + system
         - Single-core CPU user usage = delta(user) / delta(total) * 100

- Metric: Single-core CPU core virtual machine occupancy rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.guest
   - Meaning: The proportion of single-core CPU cores running on the virtual machine
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU core virtual machine occupancy = deltal(guest + guestnice) / detal(total) * 100
   - Windows collection method: N/A

- Metric: Single-core CPU hard interrupt usage
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.interrupt
   - Meaning: The proportion of time a single-core CPU spends on hard interrupts
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU hard interrupt usage = deltal(irq) / detal(total) * 100
   - Windows collection method: N/A

- Metric: Single-core CPU soft interrupt occupancy rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.softirq
   - Meaning: The proportion of time a single-core CPU spends on soft interrupts
   - Linux collection method:
         - Parse the /proc/stat file to obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU soft interrupt usage = deltal(softirq) / detal(total) * 100
   - Windows collection method: N/A

- Metric: Single-core CPU low-priority program occupancy rate
   - Type: CPU
   - Unit: %
   - Metric: cpu_detail.nice
   - Meaning: The proportion of single-core CPU used by low-priority programs executed in user mode
   - Linux collection method:
         - Obtain user, nice, sys, irq, softirq, steal, guest, guestnice, idle, iowait information by parsing the /proc/stat file
         - total = user + nice + sys + idle + irq + softirq + steal + iowait
         - Single-core CPU low-priority program occupancy = deltal(nice) / detal(total) * 100
   - Windows collection method: N/A

### CPU load

The contents of the Linux /proc/loadavg file are as follows
```shell
> cat /proc/loadavg
> 4.61 4.36 4.15 9/84 5662
> lavg_1 (4.61) 1 minute load average
> lavg_5 (4.36) 5 minute load average
> lavg_15(4.15) 15 minute load average
> nr_running (9) At the sampling time, the number of tasks in the running queue, which has the same meaning as procs_running of /proc/stat
> nr_threads (84) The number of active tasks in the system at the sampling time (excluding tasks that have finished running)
> last_pid(5662) The largest pid value, including lightweight processes, i.e. threads.
```

- Metric: 1 minute load average
   - Type: CPU
   -Unit:-
   - Metric: system.load.load1
   - Meaning: Average load of the CPU in 1 minute
   - Linux collection method:
         - Parse the first data of the /proc/loadavg file, which is the 1-minute average CPU load
   - Windows collection method: N/A
- Metric: 5 minute load average
   - Type: CPU
   -Unit:-
   - Metric: system.load.load5
   - Meaning: CPU load average over 5 minutes
   - Linux collection method:
         - Parse the second data of the /proc/loadavg file, which is the 5-minute average CPU load
   - Windows collection method: N/A

- Metric: 15-minute load average
   - Type: CPU
   -Unit:-
   - Metric: system.load.load15
   - Meaning: CPU load average over 15 minutes
   - Linux collection method:
         - Parse the third item of data in the /proc/loadavg file, which is the 15-minute average CPU load
   - Windows collection method: N/A

## DISK

- Metric: Disk IO usage
   - Type: Disk
   - Unit: %
   - Metric: io.util
   - Meaning: Percentage of time the disk was active
   - Linux collection method:
         - Parse item 13 of the /proc/diskstats file to obtain the IoTime indicator
         - Take two IoTimes within 60s per unit time, namely IoTime1 and IoTime2
         - Disk IO usage = (IOTime2 - IoTime1) / 60.0 / 1000.0
   - Windows collection method:
         - Call Win32 API `GetLogicalDriveStringsW` to obtain ReadTime and WriteTime
         - IoTime = ReadTime + WriteTime
         - Take two IoTimes per unit time, namely IoTime1 and IoTime2
         - Disk IO usage = (IOTime2 - IoTime1) / 60.0 / 1000.0

- Metric: disk write rate
   - Type: Disk
   - Unit: times/s
   - Metric: io.w_s
   - Meaning: disk writes per second
   - Linux collection method:
         - Parse item 8 of the /proc/diskstats file to obtain the WriteCount indicator
         - Take two WriteCounts within 60 seconds per unit time, namely WriteCount1 and WriteCount2.
         - Disk write rate = (WriteCount2 - WriteCount1) / 60
         - PS: Only logical partitions are reported
   - Windows collection method:
         - Call Win32 API `GetLogicalDriveStringsW` to get WriteCount
         - Take two WriteCounts within 60 seconds per unit time, namely WriteCount1 and WriteCount2.
         - Disk write rate = (WriteCount2 - WriteCount1) / 60

- Metric: Disk read rate
   - Type: Disk
   - Unit: times/s
   - Metric: io.rkb_s
   - Meaning: Disk reads per second
   - Linux collection method:
         - Parse the 4th item of each line of the /proc/diskstats file to obtain the ReadCount indicator
         - Take two ReadCounts within 60 seconds per unit time, namely ReadCount1 and ReadCount2.
         - Disk read rate = (ReadCount2 - ReadCount1) / 60
         - PS: Only logical partitions are reported
   - Windows collection method:
         - Call Win32 API `GetLogicalDriveStringsW` to get ReadCount
         - Take two ReadCounts within 60 seconds per unit time, namely ReadCount1 and ReadCount2.
         - Disk read rate = (ReadCount2 - ReadCount1) / 60

- Metric: Disk usage
   - Type: Disk
   - Unit: %
   - Metric: disk.is_use
   - Meaning: Percentage of disk used space
   - Linux collection method:
         - Call the syscall.Statfs interface to obtain the Free and Total information of the disk
         - Disk usage = (Total - Free) / Total * 100%
   - Windows collection method:
         - Call Win32 API `GetDiskFreeSpaceExW` to get the Total, Free, Used and UsedPercent of a specific disk
         - Disk usage = Used / Total * 100%

- Metric: disk free size
   - Type: Disk
   - Unit: bytes
   - Metric:disk.free
   - Meaning: The amount of remaining space on the disk
   - Linux collection method:
         - Call the unix.Statfs interface to obtain the Free and Total information of the disk
         - Free means the amount of free space on the disk
   - Windows collection method:
         - Call Win32 API `GetDiskFreeSpaceExW` to get the Total, Free, Used and UsedPercent of a specific disk
         - Free means the amount of free disk space

- Metric: total disk space size
   - Type: Disk
   - Unit: bytes
   - Metric: disk.total
   - Meaning: total disk space size
   - Linux collection method:
         - Call the unix.Statfs interface to obtain the Free and Total information of the disk
         - Total means the total disk space size
   - Windows collection method:
         - Call Win32 API `GetDiskFreeSpaceExW` to get the Total, Free, Used and UsedPercent of a specific disk
         - Total means the total disk space size

- Metric: Disk used space
   - Type: Disk
   - Unit: bytes
   - Metric:disk.used
   - Meaning: The amount of space used on the disk
   - Linux collection method:
         - Call the unix.Statfs interface to obtain the Free and Total information of the disk
         - Disk used space size = Used = Total - Free
   - Windows collection method:
         - Call Win32 API `GetDiskFreeSpaceExW` to get the Total, Free, Used and UsedPercent of a specific disk
         - Used means the amount of space used on the disk

## ENV

- Metric: Total number of processes
   - Type: Process
   - Unit: count
   - Metric: env.procs
   - Meaning: Current total number of processes
   - Linux collection method:
         - Parse the /proc/stat file to obtain the processes field, which is the current total number of processes
   - Windows collection method: N/A

- Metric: Number of running processes
   - Type: Process
   - Unit: count
   - Metric: env.proc_running_current
   - Meaning: The number of currently running processes
   - Linux collection method:
         - Parse the /proc/stat file to obtain the procs_running field, which is the number of currently running processes.
   - Windows collection method: N/A

- Metric: Number of processes waiting for IO
   - Type: Process
   - Unit: count
   - Metric: env.procs_blocked_current
   - Meaning: The number of processes currently waiting for IO
   - Linux collection method:
         - Parse the /proc/stat file to obtain the procs_block field, which is the current number of waiting processes.
   - Windows collection method: N/A

## MEMORY

- Metric: Total physical memory size
   - Type: Memory
   - Unit: KB
   - Metric: mem.total
   - Meaning: Current host physical memory size
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse the MemTotal field which is the total size of physical memory
   - Windows collection method:
         - Call Win32 API `GlobalMemoryStatusEx` to get Total, Available, Free, UsedPercent
         - The value corresponding to Total is the total size of the current machine's physical memory

- Metric: Physical memory free amount
   - Type: Memory
   - Unit: KB
   - Metric:mem.free
   - Meaning: The size of the current host physical memory in an idle state
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse the MemFree field which is the free amount of physical memory
   - Windows collection method:
         - Call Win32 API `GlobalMemoryStatusEx` to get Total, Available, Free, UsedPercent
         - The value corresponding to Free is the amount of free physical memory on the current machine.

- Metric: Cache cache space size
   - Type: Memory
   - Unit: KB
   - Metric: mem.cached
   - Meaning: The current host physical memory space used for Cache cache files
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse out the Cached field, which is the physical memory Cache size
   - Windows collection method: N/A

- Metric: Buffer space size
   - Type: Memory
   - Unit: KB
   - Metric:mem.buffer
   - Meaning: The amount of space used by the current host physical memory for Buffer
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse out the Buffers field, which is the physical memory Buffer size
   - Windows collection method: N/A
- Metric: Application memory available
   - Type: Memory
   - Unit: KB
   - Metric:mem.usable
   - Meaning: The amount of memory that the current host physical memory can use to start the application
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse the MemAvailable field to the memory size used to start the application
   - Windows collection method:
         - Call Win32 API `GlobalMemoryStatusEx` to get Total, Available, Free, UsedPercent

- Metric: Application memory availability
   - Type: Memory
   - Unit: %
   - Metric: mem.pct_usable
   - Meaning: The percentage of current host physical memory that can be used to launch applications
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse out MemTotal and MemAvailable
         - Application memory availability = MemAvailable / MemTotal * 100%
   - Windows collection method:
         - Call Win32 API `GlobalMemoryStatusEx` to get Total, Available, Free, UsedPercent
         - Application memory availability = 1 - UsedPercent

- Metric: Application memory usage
   - Type: Memory
   - Unit: KB
   - Metric:mem.used
   - Meaning: The current host physical memory is used for the size of the application
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse out MemTotal and MemAvailable
         - Application memory usage = MemTotal * (1-MemAvailable/MemTotal)
   - Windows collection method:
         - Call Win32 API `GlobalMemoryStatusEx` to get Total, Available, Free, UsedPercent
         - Application memory usage = Total * UsedPercent

- Metric: application memory usage ratio
   - Type: Memory
   - Unit: %
   - Metric: mem.pct_used
   - Meaning: The proportion of the current host physical memory used by applications
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse out MemTotal and MemAvailable
         - Application memory usage ratio = (1-MemAvailable/MemTotal) * 100%
   - Windows collection method:
         - Call Win32 API `GlobalMemoryStatusEx` to get Total, Available, Free, UsedPercent
         - Application memory usage ratio = UsedPercent

- Metric: physical memory used
   - Type: Memory
   - Unit: KB
   - Metric: mem.psc_used
   - Meaning: The size of the current physical memory that has been used
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse out MemTotal and MemAvailable
         - Size of physical memory used = MemTotal - MemAvailable
   - Windows collection method:
         - Call Win32 API `GlobalMemoryStatusEx` to get Total, Available, Free, UsedPerTotal
         - The size of physical memory that has been used = UsedPercent * Total

- Metric: Shared memory usage
   - Type: Memory
   - Unit: KB
   - Metric:mem.shared
   - Meaning: The memory size used by shared memory
   - Linux collection method:
         - Parse the /proc/meminfo file to obtain memory information and parse out ShmemHugePages
         - Memory size used by shared memory = ShmemHugePages
   - Windows collection method: N/A

## SWAP

- Metric: SWAP idle amount
   - Type: Memory
   - Unit: bytes
   - Metric: swap.free
   - Meaning: The size of the swap space in a free state
   - Linux collection method:
         - Call the interface unix.Sysinfo to obtain SWAP space related indicators Free and Total
         - The free state size of the swap space takes the corresponding value of Free
   - Windows collection method: N/A

- Metric: SWAP total amount
   - Type: Memory
   - Unit: bytes
   - Metric: swap.total
   - Meaning: total size of swap space
   - Linux collection method:
         - Call the interface unix.Sysinfo to obtain SWAP space related indicators Free and Total
         - The total amount of SWAP is taken as the corresponding value of Total
   - Windows collection method: N/A

- Metric: SWAP used
   - Type: Memory
   - Unit: bytes
   - Metric: swap.used
   - Meaning: The size of the swap space in use
   - Linux collection method:
         - Call the interface unix.Sysinfo to obtain SWAP space related indicators Free and Total
         - SWAP Used = Total - Free
   - Windows collection method: N/A

- Metric: SWAP used proportion
   - Type: Memory
   - Unit: bytes
   - Metric: swap.pct_used
   - Meaning: The proportion of the swap space in use to the total size
   - Linux collection method:
         - Call the interface unix.Sysinfo to obtain SWAP space related indicators Free and Total
         - SWAP used ratio = (Total - Free) / Total
   - Windows collection method: N/A

- Metric: Swap swap into memory size
   - Type: Memory
   - Unit: KB
   - Metric: swap.swap_in
   - Meaning: SWAP from hard disk to memory
   - Linux collection method:
         - Call the interface unix.Sysinfo to obtain SWAP space related indicators Free and Total
         - Used = Total - Free
         - Obtain SWAP status information twice per unit time and calculate Used1 and Used2 respectively.
         - Swap swap into memory size = Used2 - Used1
   - Windows collection method: N/A

- Metric: Swap swapped out memory size
   - Type: Memory
   - Unit: KB
   - Metric: swap.swap_out
   - Meaning: SWAP from hard disk to memory
   - Linux collection method:
         - Call the interface unix.Sysinfo to obtain SWAP space related indicators Free Total
         - Acquire SWAP status information twice per unit time, and calculate Free1 and Free2 respectively.
         - Swap swap out memory size = Free2 - Free1
   - Windows collection method: N/A

## NETSTAT

### NIC (network card)

- Metric: Network card incoming packets
   - Type: Network card
   - Unit: pieces/second
   - Metric: net.speed_packets_recv
   - Meaning: Rate of packets received per second
   - Linux collection method:
         - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
               - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
               - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
         - Obtain the packets values of the receiving end twice per unit time, namely packets1 and packets2.
         - The amount of packets received by the network card = (packets2 - packets1) / unit time
   - Windows collection method:
         - Call Win32 API `GetIfEntry2` to obtain network card data BytesSent, BytesRecv, PacketsSent, PacketsRecv, Errin, Errout, Dropin, Dropout
         - Get BytesRecv values twice per unit time, namely BytesRecv1 and BytesRecv2
         - Network card incoming packet calculation method = (BytesRecv2 - BytesRecv1) / unit time

- Metric: Network card outgoing packets
   - Type: Network card
   - Unit: pieces/second
   - Metric: net.speed_packets_sent
   - Meaning: Rate of packets sent per second
   - Linux collection method:
         - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
               - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
               - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
         - Obtain the packets values of the sender twice per unit time, namely packets2 and packets1.
         - The amount of packets sent by the network card = (packets2 - packets1) / unit time
   - Windows collection method:
         - Call Win32 API `GetIfEntry2` to obtain network card data BytesSent, BytesRecv, PacketsSent, PacketsRecv, Errin, Errout, Dropin, Dropout
         - Obtain the value of PacketsSent twice per unit time, namely PacketsSent1 and PacketsSent2.
         - Calculation method of packet outgoing volume of network card = (PacketsSent2 - PacketsSent1) / unit time
- Metric: network card incoming traffic
   - Type: Network card
   - Unit: bytes/s
   - Metric: net.speed_recv
   - Meaning: The number of bytes received by the network card per second
   - Linux collection method:
         - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
               - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
               - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
         - Obtain the difference in bytes from the two receiving ends per unit time, which are bytes1 and bytes2 respectively.
         - Network card incoming traffic = (bytes2 - bytes1) / unit time
   - Windows collection method:
         - Call Win32 API `GetIfEntry2` to obtain network card data BytesSent, BytesRecv, PacketsSent, PacketsRecv, Errin, Errout, Dropin, Dropout
         - Get BytesRecv values twice per unit time, namely BytesRecv1 and BytesRecv2
         - Network card incoming traffic calculation method = (BytesRecv2 - BytesRecv1) / unit time

- Metric: network card outgoing traffic
   - Type: Network card
   - Unit: bytes/s
   - Metric: net.speed_sent
   - Meaning: bytes sent by the network card per second
   - Linux collection method:
         - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
               - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
               - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
         - Obtain the bytes values of the sending end twice per unit time, which are bytes1 and bytes2 respectively.
         - Network card outgoing traffic = (bytes2 - bytes1) / unit time
   - Windows collection method:
         - Call Win32 API `GetIfEntry2` to obtain network card data BytesSent, BytesRecv, PacketsSent, PacketsRecv, Errin, Errout, Dropin, Dropout
         - Obtain BytesSent values twice per unit time, namely BytesSent1 and BytesSent2
         - Network card outgoing traffic calculation method = (BytesSent2 - BytesSent1) / unit time

- Metric: Network card error packet
   - Type: Network card
   - Unit: count
   - Metric: net.errors
   - Meaning: Total number of send or receive errors detected by the network card driver
   - Linux collection method:
         - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
             - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
             - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
         - For network card error packets, just take the data corresponding to errs. For the receiving end, take the errs of the receiving end, and for the sending end, take the errs of the sending end.
   - Windows collection method:
         - Call Win32 API `GetIfEntry2` to obtain network card data BytesSent, BytesRecv, PacketsSent, PacketsRecv, Errin, Errout, Dropin, Dropout
         - Network card error packet. When it is necessary to count the receiving end errors, it takes the value Errin; when it is necessary to count the sending end errors, it takes the value Errout.

- Metric: Network card dropped packets
   - Type: Network card
   - Unit: count
   - Metric: net.dropped
   - Meaning: Total number of packets dropped by the network card driver
   - Linux collection method:
         - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
             - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
             - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
         - The network card discards the packet and takes the data corresponding to the drop. For the receiving end, take the drop of the receiving end, and for the sending end, take the drop of the sending end.
   - Windows collection method:
         - Call Win32 API `GetIfEntry2` to obtain network card data BytesSent, BytesRecv, PacketsSent, PacketsRecv, Errin, Errout, Dropin, Dropout
         - The network card discards packets. When it is necessary to count the errors on the receiving end, it takes the value Dropin; when it is necessary to count the errors on the sending end, it takes the value Dropout.

- Metric: Network card conflict packet
   - Type: Network card
   - Unit: count
   - Metric: net.collisions
   - Meaning: Number of conflicts detected on the network card
   - Linux collection method:
     - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
       - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
       - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
       - For network card conflict packets, just take the value corresponding to colls
   - Windows collection method: N/A

- Metric: Number of network card carrier losses
   - Type: Network card
   - Unit: count
   - Metric: net.carrier
   - Meaning: Number of carrier losses detected by the device driver
   - Linux collection method:
     - Parse the /proc/net/dev file to obtain information related to the network card. The relevant information is as follows
       - Receiver: bytes, packets, errs, drop, fifo, frame, compressed, multicast
       - Sender: bytes, packets, errs, drop, fifo, colls, carrier, compressed
       - The number of network card carrier losses can be determined by the value corresponding to carrier.
   - Windows collection method: N/A

### Socket

#### TCP

- Metric: number of closing connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_closing
   - Meaning: The number of TCP connections in the closing state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_CLOSING state
         - The number of closing connections can be determined by the corresponding value of TCP_CLOSING
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the CLOSE attribute

- Metric: Number of estab connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_estab
   - Meaning: Number of TCP connections in estab state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_ESTABLISHED state
         - The number of estab connections can be taken as the corresponding value of TCP_ESTABLISHED
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the ESTABLISHED attribute

- Metric: number of finwait1 connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_finwait1
   - Meaning: Number of TCP connections in finwait1 state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_FIN_WAIT1 state
         - The number of finwait1 connections can be the corresponding value of TCP_FIN_WAIT1
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the FIN_WAIT_1 attribute

- Metric: number of finwait2 connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_finwait2
   - Meaning: Number of TCP connections in finwait2 state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_FIN_WAIT2 state
         - The number of finwait2 connections can be determined by the corresponding value of TCP_FIN_WAIT2
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the FIN_WAIT_2 attribute

- Metric: number of lastact connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_lastack
   - Meaning: The number of TCP connections in the lastact state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_LAST_ACK state
         - The number of lastact connections can be determined by the corresponding value of TCP_LAST_ACK
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the LAST_ACK attribute
         - Metric: Number of listen connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_listen
   - Meaning: The number of TCP connections in the listen state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_LISTEN state
         - The number of listen connections can be determined by the corresponding value of TCP_LISTEN
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the LISTENING attribute

- Metric: number of synrecv connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_synrecv
   - Meaning: Number of TCP connections in synrecv state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_SYN_RECV state
         - The number of synrecv connections can be determined by the corresponding value of TCP_SYN_RECV
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the SYN_RECV attribute

- Metric: number of synsent connections
   - Type: TCP
   - Unit: count
   - Metric: netstat.cur_tcp_synsent
   - Meaning: The number of TCP connections in the synsent state
   - Linux collection method:
         - Call the netlink interface to obtain the number of sockets in the TCP_SYN_SENT state
         - The number of synsent connections can be determined by the corresponding value of TCP_SYN_SENT.
   - Windows collection method:
         - Call CMD to execute the `netstat -ano -p TCP |more +4 && netstat -ano -p TCPv6 |more +4` command to obtain the corresponding value of the SYN_SENT attribute

#### UDP

- Metric: UDP received packet volume
   - Type: UDP
   - Unit: count
   - Metric: netstat.cur_udp_indatagrams
   - Meaning: UDP received packet volume
   - Linux collection method:
         - Parse the /proc/net/snmp file to obtain udp indicators InDatagrams, NoPorts, InErrors, OutDatagrams, RcvbufErrors, SndbufErrors, InCsumErrors
         - UDP received packet volume can be obtained by taking the corresponding value of InDatagrams
   - Windows collection method:
         - Call CMD to execute the `netsh interfac ipv4 show udpstats` command to obtain InDatagrams, NoPorts, InErrors, and OutDatagrams
         - UDP received packet volume can be obtained by taking the corresponding value of InDatagrams

- Metric: UDP sent packet volume
   - Type: UDP
   - Unit: count
   - Metric: netstat.cur_udp_outdatagrams
   - Meaning: UDP sending packet volume
   - Linux collection method:
         - Parse the /proc/net/snmp file to obtain udp indicators InDatagrams, NoPorts, InErrors, OutDatagrams, RcvbufErrors, SndbufErrors, InCsumErrors
         - UDP sent packets can be obtained by taking the corresponding value of OutDatagrams
   - Windows collection method:
         - Call the CMD interface to execute the `netsh interfac ipv4 show udpstats` command to obtain InDatagrams, NoPorts, InErrors, and OutDatagrams
         - UDP sent packets can be obtained by taking the corresponding value of OutDatagrams


## Time synchronization (Timesync)

On Linux, `bkmonitorbeat` queries `ntpd` and then `chrony` for time synchronization information. On Windows, check the Windows Time service (`W32Time`) and its configured time servers if time metrics are missing.

| Metric | Unit | What it measures |
| --- | --- | --- |
| `host_timesync_query_seconds_min` | Seconds | Smallest signed clock offset among successful measurements. |
| `host_timesync_query_seconds_max` | Seconds | Largest signed clock offset among successful measurements. |
| `host_timesync_query_seconds_avg` | Seconds | Sum of the signed offsets divided by the number of successful measurements. |
| `host_timesync_query_count` | Servers | Number of time servers queried successfully. |
| `host_timesync_query_error` | Servers | Number of time servers for which the query failed. |

Check the minimum and maximum together. When all offsets are negative, the minimum is farthest from zero. Check the server counts before interpreting a missing or unusual offset. Verify the available field names in the metric selector for your collector version.

## FAQ

### Why is the Linux CPU usage monitored by BlueKing different?

```
cpuUsed = user + nice + system + iowait + irq + softirq + steal + guest + guestnice #The red indicator will be calculated if it exists. If it does not exist, only the bold part will be calculated.

cpuTotal = cpuUsed + idle

cpuUsedPercent=delta(cpuUsed) / delta(cpuTotal) * 100

#steal requires Linux kernel greater than 2.6.11 support
#guest requires Linux kernel greater than 2.6.24 support
#guestnice requires Linux kernel greater than 3.2.0 support
```

Therefore, if your Linux kernel version is higher than 2.6.11, BlueKing monitoring is more accurate.



### Why does application memory usage differ in a full-system container?


In a full-system container, `/proc/meminfo` can reflect information outside the container. Values read from this file may differ from the memory used by applications inside it.
