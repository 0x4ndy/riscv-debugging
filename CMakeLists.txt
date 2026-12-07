# riscv_debugging — ESP-IDF project root
#
# The repository root *is* the firmware project, so that every path in
# riscv-debugging.md resolves exactly as written:
#
#   build/riscv_debugging.elf        the ELF you load into GDB (§2, §4)
#   idf.py -p /dev/ttyACM0 flash     build + flash from this directory
#   gdb -x gdbinit                   the automated walkthrough (§20)
cmake_minimum_required(VERSION 3.16)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(riscv_debugging)
