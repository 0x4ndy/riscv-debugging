# riscv-debugging

A hands-on guide to debugging a RISC-V target with OpenOCD + GDB by hand,
on the **Waveshare ESP32-C5-Zero** — plus the ESP-IDF firmware it
debugges. The repository root *is* the IDF project, so every path in the
guide resolves as written.

## Contents

| Path | What it is |
|---|---|
| [riscv-debugging guide]() | The walkthrough: attach, rewind, watchdog disarming, hardware breakpoints, stepping — every command typed by hand and explained |
| `main/main.c` | The demo firmware: `app_main` creates `demo_task`; the task prints a line and sleeps 5 s, forever |
| `gdbinit` | The automated version of the walkthrough (same flow, one command each) |
| `sdkconfig.defaults` | The config the guide depends on (100 Hz tick, USB-Serial-JTAG console, memory protection off, watchdogs on) |
| `CMakeLists.txt` | IDF project definition (`project(riscv-debugging)`) |

## Requirements

- ESP-IDF (with the ESP32-C5 target support) — `~/tools/esp/esp-idf` by
  default; adjust the paths below if yours lives elsewhere
- A Waveshare ESP32-C5-Zero on USB (enumerates as `/dev/ttyACM0`; the
  built-in USB-Serial-JTAG is both the console and the JTAG adapter)
- `ModemManager` disabled: `sudo systemctl disable --now ModemManager`

## Build and flash

```bash
. ~/tools/esp/esp-idf/export.sh
idf.py set-target esp32c5        # once
idf.py -p /dev/ttyACM0 flash     # build + flash
idf.py -p /dev/ttyACM0 monitor   # optional: watch it print (close it again
                                 # before debugging — OpenOCD needs the port)
```

Expected output: a boot line, then `demo_task` and `app_main` heartbeats
alternating every five seconds.

## Debug it

Follow [riscv-debugging guide]()` — the whole point of this repo. Short form:

```bash
# terminal 1
openocd -c "set ESP_RTOS none" -f board/esp32c5-builtin.cfg \
        -c "gdb memory_map disable"

# terminal 2
riscv32-esp-elf-gdb -q -x gdbinit build/riscv_debugging.elf
```

`gdbinit` connects, disarms the watchdogs around `monitor reset halt`,
arms three hardware breakpoints (the task-creation call, the task entry,
the `printf` call — exactly the C5's trigger budget), and walks you
through the scheduler switching to the new task and the print loop
cycling. `riscv-debugging.md` explains every one of those steps, what
breaks without them, and what the run looks like when it goes wrong.

## Notes on the firmware

- `CONFIG_FREERTOS_HZ=100` makes `vTaskDelay(500)` a real five seconds —
  the guide's timing arithmetic depends on it.
- `CONFIG_ESP_CONSOLE_USB_SERIAL_JTAG=y` routes `printf` to the same
  USB port that JTAG uses; while OpenOCD owns the port the console output
  goes nowhere, which the guide turns into a measurement.
- The watchdogs stay enabled on purpose: §8 is about watching them reset
  a halted core and about `esp32c5_wdt_disable`.
