/*
 * Simple Touch, Clear Message - Assistive Communication Device
 * SEH500 Fall 2025 Course Assignment
 */

#include "fsl_debug_console.h"
#include "peripherals.h"
#include "pin_mux.h"
#include "clock_config.h"
#include "board.h"
#include "fsl_gpio.h"

// Assembly functions
void setup_led(void);
void led_on(void);
void led_off(void);
void delay_cycles(uint32_t cycles);
uint32_t handle_button_press(volatile uint8_t* led_state_ptr);

volatile uint8_t led_state = 0;

// Button interrupt handler - NOW CALLS ASSEMBLY FUNCTION
void PORTD_IRQHandler(void) {
    uint32_t flags;
    uint32_t message_type;

    // Clear interrupt flag
    flags = GPIO_PortGetInterruptFlags(GPIOD);
    GPIO_PortClearInterruptFlags(GPIOD, flags);

    if (flags & (1U << 11U)) {
        // Call assembly function to handle button press logic
        message_type = handle_button_press(&led_state);

        // Send appropriate message based on return value
        if (message_type == 1) {
            PRINTF("HELP!\r\n");
        } else {
            PRINTF("Problem Resolved.\r\n");
        }
    }
}

int main(void) {
    BOARD_InitBootPins();
    BOARD_InitBootClocks();
    BOARD_InitBootPeripherals();
    BOARD_InitDebugConsole();

    // Call assembly setup function
    setup_led();

    NVIC_EnableIRQ(PORTD_IRQn);
    NVIC_SetPriority(PORTD_IRQn, 3);

    PRINTF("Ready\r\n");

    while(1) {
        __asm("nop");
    }

    return 0;
}
