/* main.c — the firmware for debugging demo.
 *
 * Two FreeRTOS tasks share the single RV32 core:
 *
 *   app_main  — the ESP-IDF entry task. Prints a boot line, creates
 *               demo_task, then heartbeats once per cycle, forever.
 *   demo_task — prints one message, then sleeps 500 ticks (5 s at the
 *               100 Hz default tick), forever.
 *
 * The firmware is deliberately boring. Its value for the walkthrough is
 * that it is *alive*: a scheduler tick, two task contexts, and printf /
 * vTaskDelay calls executing from flash — all of which behave very
 * differently under a debugger than a stopped process does on x86-64.
 */

#include <stdio.h>

#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

#define DEMO_TICKS 500 /* demo_task's sleep: 500 ticks = 5 s at 100 Hz */

static void demo_task(void *arg)
{
    unsigned long round = 0;
    (void)arg;
    for (;;) {
        printf("[demo_task] round %lu: hello from the demo task\n", round++);
        vTaskDelay(DEMO_TICKS);
    }
}

void app_main(void)
{
    unsigned long beats = 0;
    printf("[app_main] boot: creating demo_task\n");
    xTaskCreate(demo_task, "demo_task", 4096, NULL, 1, NULL);
    for (;;) {
        printf("[app_main] heartbeat #%lu\n", beats++);
        vTaskDelay(DEMO_TICKS);
    }
}
