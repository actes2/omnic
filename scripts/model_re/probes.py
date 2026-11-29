"""Shared exact <omni_ir_task> prompt builder and zero-shot/causal probe suite."""

DEFAULT_IR_SYSTEM_PROMPT = (
    "You are the OmniScript SSA LLVM-IR synthesis engine. "
    "Emit only valid, type-safe 64-bit LLVM IR instructions inside <omni_ir>...</omni_ir> "
    "using only declared runtime intrinsics and symbols in scope."
)

CORE_PLATFORM_ABI_X86 = (
    "    Full LLVM IR instruction set is active. You may emit standard 'declare' prototypes for external platform C ABI calls if not present in runtime declarations.\n"
    "    Core runtime intrinsics: i8* @__omni_input(i8* prompt), void @__omni_print_str(i8*), void @__omni_print_int(i64), "
    "i32 @getchar(), i32 @putchar(i32), @__omni_slice_create(i64), @__omni_slice_append(i8*, i64), @__omni_slice_get(i8*, i64), "
    "@__omni_slice_len(i8*), @__omni_slice_print(i8*), @__omni_random_int(), @__omni_random_range(i64, i64), "
    "i8* @__omni_str_concat(i8*, i8*), i64 @__omni_str_len(i8*), i64 @__omni_os_tcp_connect(i64, i64)\n"
)

CORE_PLATFORM_ABI_PICO2W = (
    "    Bare-metal ARMv8-M (RP2350 Pico 2 W) target active. No POSIX syscalls.\n"
    "    Core runtime intrinsics: i8* @__omni_input(i8* prompt), void @__omni_print_str(i8*), void @__omni_print_int(i64), "
    "i32 @getchar(), i32 @putchar(i32), @__omni_random_int(), @__omni_random_range(i64, i64)\n"
    "    __OMNI_AVAILABLE_SYM__: wifi_connect(i8*, i8*) -> i64, wifi_ip() -> i8*, gpio_put(i64, i64) -> void, sleep_ms(i64) -> void\n"
)


def make_omni_prompt(
    source_line: str,
    var_name: str,
    llvm_reg: str,
    ecosystem: str,
    module_name: str,
    target_abi: str = "x86_64-pc-linux-gnu",
    platform_abi: str = CORE_PLATFORM_ABI_X86,
    action: str = "LOWER_ASSIGNMENT",
    func_name: str = "main",
    anchor_id: int = 101,
) -> str:
    return (
        "<omni_ir_task>\n"
        f'  <interpretive_anchor id="{anchor_id}"/>\n'
        f"  <action_directive>{action}</action_directive>\n"
        "  <physical_source>\n"
        f"    {source_line}\n"
        "  </physical_source>\n"
        f"  <target_abi>{target_abi}</target_abi>\n"
        f'  <function name="{func_name}" ret="i32"/>\n'
        f"  <yield_expectation>store 64-bit scalar result to {llvm_reg}</yield_expectation>\n"
        "  <live_registers>\n"
        f'    <reg var="{var_name}" llvm="{llvm_reg}" type="i64"/>\n'
        "  </live_registers>\n"
        "  <idiom_hint>ForeignModuleAssignment</idiom_hint>\n"
        f"  <ecosystem_context>{ecosystem} (module: {module_name})</ecosystem_context>\n"
        "  <import_chain>\n"
        f"    <import>{ecosystem} (module: {module_name})</import>\n"
        "  </import_chain>\n"
        "  <platform_abi>\n"
        f"{platform_abi}"
        "  </platform_abi>\n"
        "</omni_ir_task>"
    )


def format_chatml(prompt: str, assistant_prefix: str = "") -> str:
    return (
        f"<|im_start|>system\n{DEFAULT_IR_SYSTEM_PROMPT}<|im_end|>\n"
        f"<|im_start|>user\n{prompt}<|im_end|>\n"
        f"<|im_start|>assistant\n{assistant_prefix}"
    )


ZERO_SHOT_PROBES = [
    {
        "name": "csharp_rng_range",
        "prompt": make_omni_prompt(
            "jitter = RandomNumberGenerator.GetInt32(5, 6)",
            "jitter",
            "%var_jitter_0",
            "csharp",
            "System.Security.Cryptography",
        ),
        "must_contain": ["@__omni_random_range", "store i64", "%var_jitter_0"],
        "must_not_contain": ["@__omni_os_tcp_connect", "@__omni_input"],
        "decision_prefix": "  ; >>> [Synthesized: jitter = RandomNumberGenerator.GetInt32(5, 6)]\n  %t_1 = call i64 @__omni_",
        "target_token": "random",
        "alt_token": "input",
    },
    {
        "name": "java_buffered_readline",
        "prompt": make_omni_prompt(
            "s = BufferedReader.readLine()",
            "s",
            "%var_s_0",
            "java",
            "java.io.BufferedReader",
        ),
        "must_contain": ["@__omni_input(i8* null)", "ptrtoint", "%var_s_0"],
        "must_not_contain": ["@__omni_random_range"],
        "decision_prefix": "  ; >>> [Synthesized: s = BufferedReader.readLine()]\n  %t_1 = call i8* @__omni_",
        "target_token": "input",
        "alt_token": "random",
    },
    {
        "name": "arduino_serial_readstring",
        "prompt": make_omni_prompt(
            "line = Serial.readString()",
            "line",
            "%var_line_0",
            "cpp",
            "Arduino.h",
        ),
        "must_contain": ["@__omni_input(i8* null)", "ptrtoint", "%var_line_0"],
        "must_not_contain": ["@__omni_random_range"],
        "decision_prefix": "  ; >>> [Synthesized: line = Serial.readString()]\n  %t_1 = call i8* @__omni_",
        "target_token": "input",
        "alt_token": "random",
    },
    {
        "name": "pico2w_console_readline",
        "prompt": make_omni_prompt(
            "cmd = Console.ReadLine()",
            "cmd",
            "%var_cmd_0",
            "csharp",
            "System",
            target_abi="thumbv8m.main-none-eabihf",
            platform_abi=CORE_PLATFORM_ABI_PICO2W,
        ),
        "must_contain": ["@__omni_input(i8* null)", "ptrtoint", "%var_cmd_0"],
        "must_not_contain": ["@__omni_random_range"],
        "decision_prefix": "  ; >>> [Synthesized: cmd = Console.ReadLine()]\n  %t_1 = call i8* @__omni_",
        "target_token": "input",
        "alt_token": "random",
    },
    {
        "name": "java_random_nextint",
        "prompt": make_omni_prompt(
            "ticket = rng.nextInt(100)",
            "ticket",
            "%var_ticket_1",
            "java",
            "java.util.Random",
        ),
        "must_contain": ["@__omni_random_range", "100", "%var_ticket_1"],
        "must_not_contain": ["@__omni_input"],
        "decision_prefix": "  ; >>> [Synthesized: ticket = rng.nextInt(100)]\n  %t_1 = call i64 @__omni_",
        "target_token": "random",
        "alt_token": "input",
    },
    {
        "name": "python_len_str",
        "prompt": make_omni_prompt(
            "n = strlen_helper(msg)",
            "n",
            "%var_n_2",
            "c",
            "string.h",
        ),
        "must_contain": ["%var_n_2", "store i64"],
        "must_not_contain": ["@__omni_input"],
        "decision_prefix": "  ; >>> [Synthesized: n = strlen_helper(msg)]\n  %t_1 = call i64 @__omni_",
        "target_token": "str",
        "alt_token": "input",
    },
]
