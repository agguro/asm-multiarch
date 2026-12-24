// Fixed boot destinations only. No Flash/option-byte writes.
#include <Arduino.h>
#include <stm32h7xx_hal.h>
#include <cmsis_os2.h>
#include <stdint.h>

extern void _ontouch1200bps_();
extern "C" __attribute__((noreturn))
void boot_st_handoff(uint32_t initial_msp, uint32_t thumb_entry);

namespace {
constexpr uint32_t rom_vectors = 0x1ff09800u;
constexpr uint32_t rom_begin = 0x1ff00000u;
constexpr uint32_t rom_end = 0x1ff1e800u;
constexpr uint32_t axi_sram_begin = 0x24000000u;
constexpr uint32_t axi_sram_end = 0x24080000u;

bool read_vectors(uint32_t &sp, uint32_t &pc) {
    auto vectors = reinterpret_cast<volatile const uint32_t *>(rom_vectors);
    sp = vectors[0];
    pc = vectors[1];
    return (sp > axi_sram_begin && sp <= axi_sram_end && !(sp & 7u)
        && (pc & 1u) && (pc & ~1u) >= rom_begin && (pc & ~1u) < rom_end);
}

bool privileged_thread() {
    return __get_IPSR() == 0u && (__get_CONTROL() & 1u) == 0u
        && __get_PRIMASK() == 0u;
}

void normal_reset() {
    NVIC_SystemReset();
    for (;;) {}
}

// Stop the USB device link before reconfiguring clocks. The GIGA
// may have two OTG instances; only touch enabled device-mode cores.
void disconnect_usb(USB_OTG_GlobalTypeDef *usb) {
    if ((usb->GINTSTS & USB_OTG_GINTSTS_CMOD) == 0u) {
        auto dev = reinterpret_cast<USB_OTG_DeviceTypeDef *>(
            reinterpret_cast<uintptr_t>(usb) + USB_OTG_DEVICE_BASE);
        dev->DCTL |= USB_OTG_DCTL_SDIS;
    }
}
} // namespace

extern "C" bool boot_st_supported() {
    uint32_t sp, pc;
    return privileged_thread() && read_vectors(sp, pc);
}

extern "C" void boot_arduino() {
    // Official GIGA core callback: writes its own RTC backup marker
    // and requests a system reset. No option bytes are changed.
    _ontouch1200bps_();
    normal_reset();
}

extern "C" void boot_st() {
    uint32_t sp, pc;
    if (!privileged_thread() || !read_vectors(sp, pc))
        normal_reset();

    // Allow time for the CDC acknowledgement to reach Linux.
    delay(150);
#if defined(USB_OTG_HS) && defined(RCC_AHB1ENR_USB1OTGHSEN)
    if (RCC->AHB1ENR & RCC_AHB1ENR_USB1OTGHSEN) disconnect_usb(USB_OTG_HS);
#endif
#if defined(USB_OTG_FS) && defined(RCC_AHB1ENR_USB2OTGFSEN)
    if (RCC->AHB1ENR & RCC_AHB1ENR_USB2OTGFSEN) disconnect_usb(USB_OTG_FS);
#endif
    delay(150);

    // Keep interrupt-driven HAL timing available for RCC deinit but
    // do not let the RTOS schedule other application threads.
    if (osKernelGetState() == osKernelRunning && osKernelLock() < 0)
        normal_reset();
    if (HAL_RCC_DeInit() != HAL_OK)
        normal_reset();

    __disable_irq();
    SysTick->CTRL = 0u;
    SysTick->LOAD = 0u;
    SysTick->VAL = 0u;

    // Reset USB controllers, not Flash or protection configuration.
#if defined(__HAL_RCC_USB1_OTG_HS_FORCE_RESET)
    __HAL_RCC_USB1_OTG_HS_FORCE_RESET();
    __DSB();
    __HAL_RCC_USB1_OTG_HS_RELEASE_RESET();
#endif
#if defined(__HAL_RCC_USB2_OTG_FS_FORCE_RESET)
    __HAL_RCC_USB2_OTG_FS_FORCE_RESET();
    __DSB();
    __HAL_RCC_USB2_OTG_FS_RELEASE_RESET();
#endif
    const uint32_t banks = (SCnSCB->ICTR & 0x0fu) + 1u;
    for (uint32_t bank = 0; bank < banks; ++bank) {
        NVIC->ICER[bank] = 0xffffffffu;
        NVIC->ICPR[bank] = 0xffffffffu;
    }
    SCB->ICSR = SCB_ICSR_PENDSTCLR_Msk | SCB_ICSR_PENDSVCLR_Msk;

    if (SCB->CCR & SCB_CCR_DC_Msk) SCB_DisableDCache();
    if (SCB->CCR & SCB_CCR_IC_Msk) SCB_DisableICache();
    MPU->CTRL = 0u;
    SCB->SHCSR = 0u;
    SCB->VTOR = rom_vectors;
    __DSB();
    __ISB();
    boot_st_handoff(sp, pc);
}
