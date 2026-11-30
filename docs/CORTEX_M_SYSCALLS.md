# OmniScript Cortex-M & CYW43439 Syscall Grammar Reference

> **Targets**: Raspberry Pi **Pico** (`RP2040`), **Pico W** (`RP2040` + `CYW43439`), **Pico 2** (`RP2350`), and **Pico 2 W** (`RP2350` + `CYW43439`).  
> **Ground Truth**: Extracted directly from `crates/omni_preamble/src/lib.rs` and `crates/omni_verify/src/cortex_m/{chip.rs,runtime_fw.rs,usb_cdc_fw.rs,cyw43_fw.rs}`.  
> **Zero External Toolchains**: `omnic` lowers LLVM SSA IR directly to ARMv6-M / ARMv8-M.main Thumb machine code and emits both `.uf2` and `.elf` with no `arm-none-eabi-gcc`, no `clang`, no `pico-sdk`, and no `lwIP`.

---

## 1. On-the-Fly Target Context Injection

OmniScript does **not** hardcode board APIs into the core compiler grammar. Instead, invoking a Cortex-M architecture — either via a virtual HAL `import` in source or via `--platform <board>` on the CLI — **dynamically injects the target's `extern fn` syscall prelude into the compilation context on the fly**:

1. **AST Injection**: `omni_preamble` parses `PICO_HAL_BASE_PRELUDE` or `PICO_HAL_FULL_PRELUDE` and merges its `extern fn` declarations into the module's symbol table (`extern_functions`).
2. **Auto-Platform Inference (`--platform auto`)**: Importing a board HAL automatically selects the corresponding ARM target triple and chip profile — no `--platform` flag is required.
3. **AI Mid-Layer Surfacing (`<platform_abi>`)**: Every injected syscall is automatically surfaced to the in-process GGUF model via `<platform_abi>` and `__OMNI_AVAILABLE_SYM__`, allowing polyglot/foreign calls (e.g., `Serial.readString()`, `Console.ReadLine()`) to lower directly onto the active target ABI.
4. **Fail-Closed Isolation**: On desktop targets without a `pico*` import, none of these syscalls exist in scope and referencing them fails closed with `[OMNIC SEMANTIC / LOWERING ERROR]`.

### Target Invocation & Syscall Call Grammar (EBNF)

```ebnf
pico_import     = "import" , ( '"' , pico_module , '"' | "'" , pico_module , "'" ) ,
                  [ "as" , raw_ident ] , [ ";" ] ;

pico_module     = "pico" | "pico/net"
                | "picow" | "pico-w"
                | "pico2" | "pico-2"
                | "pico2w" | "pico-2-w"
                | "rp2040" | "rp2350" ;

hal_syscall     = [ raw_ident , "." ] , ( base_hal_fn | cyw43_hal_fn ) , "(" , [ arg_list ] , ")" ;

base_hal_fn     = "mmio_read32" | "mmio_write32" | "mem_read8" | "mem_write8"
                | "gpio_init" | "gpio_set_dir" | "gpio_put" | "gpio_toggle" | "gpio_get"
                | "sleep_ms" | "sleep_us" | "time_us" | "time_us_64"
                | "pio_instr_write" | "pio_sm_config_and_enable"
                | "pio_sm_put" | "pio_sm_get" | "pio_sm_exec"
                | "uart_putc" | "uart_puts" | "usb_cdc_getc" ;

cyw43_hal_fn    = "cyw43_init" | "cyw43_gpio_put" | "cyw43_led_init" | "cyw43_led_put"
                | "wifi_connect" | "wifi_ip"
                | "ws_listen" | "ws_poll" | "ws_send" | "ws_is_open"
                | "tcp_listen" | "tcp_poll" | "tcp_send" | "tcp_is_open" | "tcp_close" ;
```

Both **unqualified** (`gpio_put(25, 1)`, `wifi_ip()`) and **aliased** (`import "pico2w" as hw; hw.wifi_ip()`) invocations resolve to the identical `extern fn` symbol.

### Platform / Import → Prelude Resolution Matrix

| CLI `--platform` / Source `import` | Auto-Selected Target Triple | Chip Profile | Injected Prelude | CYW43439 Wireless |
| :--- | :--- | :--- | :--- | :---: |
| Desktop (`linux`/`macos`/`windows`), no `import "pico*"` | Host triple | None | None (fails closed) | Disabled |
| `--platform pico` or `import "rp2040"` | `thumbv6m-none-eabi` | `RP2040` | `PICO_HAL_BASE_PRELUDE` | Disabled |
| `--platform pico2` or `import "pico2"` / `"pico-2"` / `"rp2350"` | `thumbv8m.main-none-eabihf` | `RP2350` | `PICO_HAL_BASE_PRELUDE` | Disabled |
| `import "pico"` | `thumbv6m-none-eabi` | `RP2040` | `PICO_HAL_FULL_PRELUDE` | Enabled |
| `--platform picow` or `import "picow"` / `"pico-w"` / `"pico/net"` | `thumbv6m-none-eabi` | `RP2040` | `PICO_HAL_FULL_PRELUDE` | Enabled |
| `--platform pico2w` or `import "pico2w"` / `"pico-2-w"` | `thumbv8m.main-none-eabihf` | `RP2350` | `PICO_HAL_FULL_PRELUDE` | Enabled |

---

## 2. Cortex-M Chip Profiles & Hardware Memory Maps

Defined in `crates/omni_verify/src/cortex_m/chip.rs`:

| Parameter | RP2040 (`pico` / `picow`) | RP2350 (`pico2` / `pico2w`) |
| :--- | :--- | :--- |
| **Core / ISA** | Dual Cortex-M0+ (`thumbv6m-none-eabi`, Thumb-1) | Dual Cortex-M33 (`thumbv8m.main-none-eabihf`, Thumb-2) |
| **UF2 Family ID** | `0xE48B_FF56` (`RP2040`) | `0xE48B_FF59` (`RP2350_ARM_S`) |
| **Boot Header** | 256-byte IEEE 802.3 CRC-32 `boot2` at `0x1000_0000` | `PICOBIN IMAGE_DEF` block (Mask ROM XIP) |
| **Flash / Vector Table VMA** | `0x1000_0000` / `0x1000_0100` | `0x1000_0000` / `0x1000_0000` |
| **SRAM Range / Initial MSP** | `0x2000_0000` .. `0x2004_2000` (264 KB) | `0x2000_0000` .. `0x2008_2000` (520 KB) |
| **Heap Range** | `0x2000_4000` .. `0x2003_8000` (208 KB) | `0x2000_4000` .. `0x2007_8000` (464 KB) |
| **`CLK_SYS` / `CLK_USB`** | `125 MHz` (1500 MHz VCO ÷ 6 ÷ 2) / `48 MHz` | `150 MHz` (1500 MHz VCO ÷ 5 ÷ 2) / `48 MHz` |
| **`XOSC` / `PLL_SYS` / `PLL_USB`** | `0x4002_4000` / `0x4002_8000` / `0x4002_C000` | `0x4004_8000` / `0x4005_0000` / `0x4005_8000` |
| **`CLOCKS` / `RESETS`** | `0x4000_8000` / `0x4000_C000` | `0x4001_0000` / `0x4002_0000` |
| **`IO_BANK0` / `PADS_BANK0`** | `0x4001_4000` / `0x4001_C000` | `0x4002_8000` / `0x4003_8000` (clears ISO bit 8) |
| **`UART0` / `TIMER`** | `0x4003_4000` / `0x4005_4000` | `0x4007_0000` / `0x400B_0000` (`TICKS`: `0x4010_8000`) |
| **`USB_DPRAM` / `USB_REGS` / IRQ** | `0x5010_0000` / `0x5011_0000` / IRQ 5 | `0x5010_0000` / `0x5011_0000` / IRQ 14 |
| **`PIO0` / `PIO1` / `PIO2`** | `0x5020_0000` / `0x5030_0000` / — | `0x5020_0000` / `0x5030_0000` / `0x5040_0000` |
| **`SIO` Base** | `0xD000_0000` (`OE_SET +0x24`, `OUT_SET +0x14`) | `0xD000_0000` (`OE_SET +0x38`, `OUT_SET +0x18`) |

---

## 3. Cortex-M 64-Bit Register-Pair Syscall ABI

All Cortex-M `extern fn` syscalls follow OmniScript's uniform 64-bit register-pair ABI (`crates/omni_verify/src/cortex_m/ir_lower.rs`):

- **Arguments**: Every parameter is passed as a 64-bit `i64` (strings via `ptrtoint i8* ... to i64`):
  - Arg 0: `r0` (low 32 bits) : `r1` (high 32 bits)
  - Arg 1: `r2` (low 32 bits) : `r3` (high 32 bits)
  - Arg 2+: 8-byte aligned stack slots (`[sp + 0]`, `[sp + 8]`, ...)
- **Return Value**:
  - `int` (`i64`): `r0:r1` (sign-extended 32-bit hardware results in `r0`, `r1 = 0` or sign bit)
  - `str` (`i8*`): 32-bit pointer in `r0`
  - `float` (`double`): IEEE-754 64-bit in `r0:r1`

---

## 4. Base Cortex-M HAL Syscalls (`PICO_HAL_BASE_PRELUDE` — 21 Syscalls)

Available on **all** Pico targets (`pico`, `picow`, `pico2`, `pico2w`).

### 4.1 Raw MMIO & Memory Access

| Syscall Signature | Semantics |
| :--- | :--- |
| `mmio_read32(addr: int) -> int` | Volatile 32-bit word read from physical/peripheral address `addr` (`ldr r0, [r0]`). |
| `mmio_write32(addr: int, val: int) -> int` | Volatile 32-bit word write of `val` to `addr` (`str r2, [r0]`). |
| `mem_read8(addr: int) -> int` | Unsigned 8-bit byte read (`ldrb`) from `addr` (returns `0..255`). |
| `mem_write8(addr: int, val: int) -> int` | 8-bit byte write (`strb`) of `val & 0xFF` to `addr`. |

### 4.2 GPIO (`SIO` / `IO_BANK0` / `PADS_BANK0`)

| Syscall Signature | Semantics |
| :--- | :--- |
| `gpio_init(pin: int) -> int` | Selects `FUNCSEL = 5` (SIO) on `IO_BANK0`, configures `PADS_BANK0` (clears RP2350 pad isolation bit 8), and initializes `pin` for software I/O. |
| `gpio_set_dir(pin: int, out: int) -> int` | Sets `pin` direction via `SIO` `GPIO_OE_SET` (`out != 0`) or `GPIO_OE_CLR` (`out == 0`). |
| `gpio_put(pin: int, val: int) -> int` | Drives `pin` high (`val != 0`, `GPIO_OUT_SET`) or low (`val == 0`, `GPIO_OUT_CLR`). |
| `gpio_toggle(pin: int) -> int` | Atomically toggles `pin` output state via `SIO` `GPIO_OUT_XOR`. |
| `gpio_get(pin: int) -> int` | Reads current input level of `pin` from `SIO` `GPIO_IN` (`0` or `1`). |

### 4.3 Hardware Timers

| Syscall Signature | Semantics |
| :--- | :--- |
| `sleep_ms(ms: int) -> int` | Busy-waits `ms` milliseconds using the 1 MHz hardware timer (`TIMERAWL`). |
| `sleep_us(us: int) -> int` | Busy-waits `us` microseconds using the 1 MHz hardware timer (`TIMERAWL`). |
| `time_us() -> int` | Returns the lower 32-bit microsecond counter (`TIMERAWL`) since boot. |
| `time_us_64() -> int` | Returns the full 64-bit monotonic microsecond counter (`TIMERAWH:TIMERAWL`) since boot. |

### 4.4 Programmable I/O (PIO0 / PIO1 / PIO2)

| Syscall Signature | Semantics |
| :--- | :--- |
| `pio_instr_write(pio_idx: int, slot: int, instr: int) -> int` | Writes a 16-bit `pioasm` instruction word into PIO `pio_idx` (`0..1` RP2040, `0..2` RP2350) instruction memory `INSTR_MEM[slot]` (`slot` `0..31`). |
| `pio_sm_config_and_enable(pio_idx: int, sm: int, wrap_bottom: int, wrap_top: int, sideset_pin: int, out_pin: int, clkdiv_int: int) -> int` | Configures state machine `sm` (`0..3`) wrap bounds, sideset/out pin bases, integer clock divider, and enables the SM in `CTRL`. |
| `pio_sm_put(pio_idx: int, sm: int, word: int) -> int` | Blocking push of 32-bit `word` into `TXF[sm]` (polls `FSTAT` TXFULL). |
| `pio_sm_get(pio_idx: int, sm: int) -> int` | Blocking pop of 32-bit word from `RXF[sm]` (polls `FSTAT` RXEMPTY). |
| `pio_sm_exec(pio_idx: int, sm: int, instr: int) -> int` | Immediately executes a single 16-bit PIO instruction on state machine `sm` via `SM_INSTR`. |

### 4.5 Dual-Console Serial (USB CDC-ACM + Hardware UART0)

| Syscall Signature | Semantics |
| :--- | :--- |
| `uart_putc(ch: int) -> int` | Writes byte `ch` to both hardware `UART0` (`GP0`/`GP1`, `115200 8N1`) and USB CDC-ACM (`/dev/ttyACM0`). |
| `uart_puts(s: str) -> int` | Writes NUL-terminated string `s` to both `UART0` and USB CDC-ACM. |
| `usb_cdc_getc() -> int` | Non-blocking read from the USB CDC-ACM RX ring buffer (returns byte `0..255` or `-1` if empty). |

**Universal Console Teeing**: Standard OmniScript `print()`, `puts()`, `putchar()`, `input()`, and `getchar()` automatically tee across **both** USB CDC-ACM (`2e8a:000a`, `/dev/ttyACM0`, full-speed USB 2.0 ISR driver) and hardware `UART0` (`GP0`=TX, `GP1`=RX, `115200 8N1`). Transitioning `/dev/ttyACM0` to **1200 baud** (`SET_LINE_CODING(1200)`) triggers a hands-free BootROM `BOOTSEL` reboot via `__omni_usb_rom_bootsel`.

---

## 5. CYW43439 Wireless & OmniNet Syscalls (`PICO_HAL_FULL_PRELUDE` — +15 Syscalls)

Available on wireless boards (`picow`, `pico2w`, or `import "pico"` / `"pico/net"`).

### Hardware Interface & Embedded Stack
- **3-Wire gSPI Pinout** (cycle-accurate bit-bang in `cyw43_fw.rs`):
  - `GP23`: `WL_REG_ON` (CYW43439 power enable)
  - `GP24`: `WL_DIO` (bidirectional data / IRQ)
  - `GP25`: `WL_CS` (active-low chip select)
  - `GP29`: `WL_CLK` (gSPI clock)
- **Embedded Blobs**: CYW43439 A0 firmware, NVRAM, and CLM blobs are compiled directly into flash.
- **Self-Hosted OmniNet Stack** (`cyw43_ws_stack.omni`): Pure OmniScript SDPCM/BCDC, CLM load, WPA2-PSK join, Ethernet, ARP, IPv4, automatic ICMP Echo (ping) responder, DHCPv4 client, UDP `:1425` LAN discovery beacon (`"OMNI_PICO2W ip=<ip> ws_port=<port>"` every 2s), TCP state machine, SHA-1, Base64, RFC 6455 WebSocket server, and raw TCP socket server.

### 5.1 CYW43439 Chip & Onboard LED

| Syscall Signature | Semantics |
| :--- | :--- |
| `cyw43_init() -> int` | Powers on `WL_REG_ON` (`GP23`), initializes 3-wire gSPI, uploads CYW43439 A0 firmware + NVRAM + CLM, and brings up the wireless core (`0` on success, `< 0` on error). |
| `cyw43_gpio_put(wl_pin: int, val: int) -> int` | Drives CYW43439 internal GPIO `wl_pin` (`0` = onboard LED on Pico W / Pico 2 W) high (`val != 0`) or low (`val == 0`) via BCDC `gpioout` iovar. |
| `cyw43_led_init() -> int` | Convenience wrapper that initializes the CYW43439 (if not yet booted) for onboard LED control. |
| `cyw43_led_put(val: int) -> int` | Sets the onboard Pico W / Pico 2 W LED (`wl_pin = 0`) on (`val != 0`) or off (`val == 0`). |

### 5.2 Wi-Fi & DHCPv4

| Syscall Signature | Semantics |
| :--- | :--- |
| `wifi_connect(ssid: str, password: str) -> int` | Boots CYW43439 (if needed), joins the 2.4 GHz WPA2-PSK network `(ssid, password)`, and completes DHCPv4 lease acquisition (`0` on success, `< 0` on failure). |
| `wifi_ip() -> str` | Returns the acquired IPv4 address as a dotted-quad string (e.g., `"192.168.1.42"`), or `"0.0.0.0"` if disconnected. |

### 5.3 RFC 6455 WebSocket Server

| Syscall Signature | Semantics |
| :--- | :--- |
| `ws_listen(port: int) -> int` | Binds the bare-metal RFC 6455 WebSocket server to TCP `port` (typically `1424`) and begins advertising `ws_port=<port>` on UDP discovery `:1425`. |
| `ws_poll() -> str` | Pumps CYW43439 RX, ARP, ICMP ping, DHCP renewal, UDP discovery beacon, TCP state machine, and RFC 6455 handshake/unmasking. Returns the next received text frame payload or `""` if none. |
| `ws_send(msg: str) -> int` | Encodes and transmits `msg` as an RFC 6455 text frame to the connected WebSocket client (`0` on success). |
| `ws_is_open() -> int` | Returns `1` if a WebSocket client handshake is established and open, `0` otherwise. |

### 5.4 Raw TCP Socket Server

| Syscall Signature | Semantics |
| :--- | :--- |
| `tcp_listen(port: int) -> int` | Binds the bare-metal raw TCP socket listener to `port`. |
| `tcp_poll() -> str` | Pumps the OmniNet stack (ARP, ICMP ping, UDP beacon, TCP state machine) and returns the next received TCP payload string, or `""` if none. |
| `tcp_send(msg: str) -> int` | Sends raw bytes `msg` over the active TCP connection (`0` on success). |
| `tcp_is_open() -> int` | Returns `1` if a TCP client connection is in `ESTABLISHED` state, `0` otherwise. |
| `tcp_close() -> int` | Sends TCP `FIN` and resets the active socket back to `LISTEN`. |

---

## 6. Reset Sequence, SRAM Scratch Layout & Internal Firmware Intrinsics

On cold Power-On Reset (POR), `Reset_Handler` (`crates/omni_verify/src/cortex_m/runtime_fw.rs`) enforces hardware bring-up invariants before entering user `main`:

1. **VTOR & Clocks**: Sets `VTOR`, starts `XOSC` (`STARTUP = 188`, ~4 ms), switches `CLK_REF` to `XOSC`, locks `PLL_SYS` (`125 MHz` RP2040 / `150 MHz` RP2350) and `PLL_USB` (`48.000 MHz`), and enables `CLK_USB`.
2. **Post-Clock `USBCTRL` Unreset**: Holds `USBCTRL` in reset until `CLK_USB` is active at 48 MHz, then clears `RESETS.USBCTRL` and polls `RESET_DONE` before initializing USB DPRAM and enabling the D+ pull-up.
3. **Cold SRAM Scratch Zeroing**: Zeroes `0x2000_000C..0x2000_001F` (including `net_ctx_ptr` at `0x2000_001C`) so cold POR SRAM garbage never faults `cyw43_gpio_put`.
4. **Internal Firmware Entrypoints** (linked automatically when referenced by the OmniNet / USB CDC runtime; not part of the user HAL prelude):
   - **gSPI / CYW43**: `__omni_cyw43_gspi_write_bytes`, `__omni_cyw43_gspi_read_bytes`, `__omni_cyw43_gspi_write_u32`, `__omni_cyw43_gspi_read_u32`, `__omni_cyw43_fw_ptr`, `__omni_cyw43_nvram_ptr`, `__omni_cyw43_clm_ptr`, `__omni_cyw43_pads_base`, `__omni_cyw43_sram_scratch`
   - **USB CDC-ACM**: `USBCTRL_ISR`, `__omni_usb_irq_mask`, `__omni_usb_crit_enter`, `__omni_usb_crit_exit`, `__omni_usb_dpram_arm`, `__omni_usb_zero_dpram`, `__omni_usb_desc_ptr`, `__omni_usb_rom_bootsel`

---

## 7. Quick-Start Examples

### Pico / Pico 2 GPIO Blink (Unqualified Injection)
```python
import "pico2"

def main():
    gpio_init(25)
    gpio_set_dir(25, 1)
    while True:
        gpio_toggle(25)
        sleep_ms(500)
```
Build with auto-platform inference:
```bash
omnic build blink.omni -o blink.uf2
```

### Pico 2 W Wi-Fi + Raw TCP Server (Aliased Injection)
```python
import "pico2w" as hw

def main():
    hw.cyw43_led_init()
    hw.cyw43_led_put(1)
    if hw.wifi_connect("YOUR_WIFI_SSID", "YOUR_WIFI_PASSWORD") == 0:
        print("IP:", hw.wifi_ip())
        hw.tcp_listen(8080)
        while True:
            msg = hw.tcp_poll()
            if len(msg) > 0:
                hw.tcp_send("echo: " + msg)
```
Build & flash:
```bash
omnic build server.omni -o server.uf2
picotool load -f -v -x server.uf2
```
