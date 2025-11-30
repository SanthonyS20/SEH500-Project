/*
 * Simple Touch, Clear Message - Assembly Code
 * LED and Button GPIO Configuration
 */

.syntax unified
.cpu cortex-m4
.thumb

.text

.global setup_led
.global led_on
.global led_off
.global delay_cycles
.global handle_button_press

.type setup_led, %function
.type led_on, %function
.type led_off, %function
.type delay_cycles, %function
.type handle_button_press, %function

// Sets up the LED and button hardware
setup_led:
    push {r4, lr}

    // Turn on the clocks
    ldr r1, =0x40048038
    ldr r0, [r1]
    orr r0, r0, #(1<<11)
    orr r0, r0, #(1<<12)
    str r0, [r1]

    // Configure pin C9 as LED
    ldr r1, =0x4004B024
    mov r0, #0x100
    str r0, [r1]

    // Make pin C9 an output
    ldr r1, =0x400FF094
    ldr r0, [r1]
    orr r0, r0, #(1<<9)
    str r0, [r1]

    // Turn LED off to start
    ldr r1, =0x400FF080
    ldr r0, [r1]
    orr r0, r0, #(1<<9)
    str r0, [r1]

    // Configure pin D11 for button with interrupt
    ldr r1, =0x4004C02C
    ldr r0, =0x000A0107
    str r0, [r1]

    pop {r4, pc}

// Turn the red LED on
led_on:
    push {r4, lr}
    ldr r1, =0x400FF080
    ldr r0, [r1]
    bic r0, r0, #(1<<9)
    str r0, [r1]
    pop {r4, pc}

// Turn the red LED off
led_off:
    push {r4, lr}
    ldr r1, =0x400FF080
    ldr r0, [r1]
    orr r0, r0, #(1<<9)
    str r0, [r1]
    pop {r4, pc}

// Delay function for debouncing
delay_cycles:
    push {r4, lr}
    mov r4, r0
delay_loop:
    subs r4, r4, #1
    bne delay_loop
    pop {r4, pc}

// Handle button press logic
handle_button_press:
    push {r4, r5, r6, lr}
    mov r6, r0              // Save led_state

    // Debounce delay
    ldr r0, =100000
    bl delay_cycles

    // Read current LED state
    ldr r4, [r6]            // Load led_state value

    // Check if state is 0 (LED off)
    cmp r4, #0
    beq turn_on_help

    // State is 1, turn off and send OK
    bl led_off
    mov r4, #0              // New state = 0
    str r4, [r6]            // Save new state
    mov r0, #0              // Return 0 (send "OK")
    b handle_done

turn_on_help:
    // State is 0, turn on and send HELP
    bl led_on
    mov r4, #1              // New state = 1
    str r4, [r6]            // Save new state
    mov r0, #1              // Return 1 (send "HELP")

handle_done:
    pop {r4, r5, r6, pc}

.end
