# gdbinit — the automated walkthrough of riscv-debugging demo
#
# Prerequisite: OpenOCD running per riscv-debugging walkthrough:
#   openocd -c "set ESP_RTOS none" -f board/esp32c5-builtin.cfg \
#           -c "gdb memory_map disable"
#
# Usage:
#   riscv32-esp-elf-gdb -q -x gdbinit build/riscv_debugging.elf
#
# The manual, command-by-command version of every step below is
# described in the walkthrough.

set pagination off
set confirm off
set remotetimeout 20

# --- connect ------------------------------------------------------------
target extended-remote :3333

# --- policy: hardware breakpoints + fast memory path, BEFORE the
#     watchdog helper touches registers ----------------------------------
monitor gdb breakpoint_override hard
monitor riscv set_mem_access sysbus progbuf abstract

# --- rewind, watchdogs out of the way -----------------------------------
monitor esp32c5_wdt_disable
monitor reset halt
monitor esp32c5_wdt_disable

# --- addresses from symbols ---------------------------------------------
set $createcall = (unsigned long)&app_main + 48
set $task       = (unsigned long)&demo_task
set $loop       = (unsigned long)&demo_task + 8
set $printfcall = (unsigned long)&demo_task + 20
printf "createcall=0x%x  task=0x%x  loop=0x%x  printfcall=0x%x\n", \
       $createcall, $task, $loop, $printfcall

# --- arm all three triggers and run -------------------------------------
hbreak *$createcall
hbreak *$task
hbreak *$printfcall
continue

# --- BP1: app_main's task-creation call — inspect, then move on
#     quickly; the reset-vector watchdog window is still open ------------
info registers pc ra sp
info registers a0 a1 a2 a3 a4 a5 a6 a7
si

delete 1
continue

# --- BP2: task entry — the context switch -------------------------------
info registers pc ra sp

delete 2
continue

# --- BP3: the printf call -----------------------------------------------
info registers a0 s0
x/s (char*)$a0

delete 3
hbreak *$loop
continue

info symbol $pc
printf "\nTour complete: demo_task is cycling through its print loop.\n"
printf "Leave with 'monitor reset run' then 'detach'.\n"
