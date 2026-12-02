# OmniScript Formal Language Grammar & Semantic Specification (EBNF)

> **Notation**: ISO/IEC 14977 **Extended Backus–Naur Form (EBNF)** (Niklaus Wirth, 1977).  
> **Ground Truth**: Extracted directly from `crates/omni_parser/src/lib.rs`, `crates/omni_preamble/src/lib.rs`, and `crates/omni_codegen/src/lib.rs` as of `omnic v0.5.1`.  
> **Purpose**: Authoritative, living reference of every syntactic form and semantic lowering contract accepted by `omnic` today — usable by compiler engineers, external tooling (LSPs, highlighters, Tree-sitter grammars, static analyzers), and AI synthesis dataset generators.

---

## 1. EBNF Meta-Syntax Legend

| Symbol | Meaning |
| :--- | :--- |
| `=` | Defining symbol ("is defined as") |
| `,` | Concatenation (sequence) |
| `\|` | Alternation (choice) |
| `[ ... ]` | Optional (0 or 1 occurrence) |
| `{ ... }` | Repetition (0 or more occurrences) |
| `( ... )` | Grouping |
| `"..."` / `'...'` | Terminal literal string |
| `-` | Exception (set difference) |
| `;` | Rule terminator |
| `(* ... *)` | Meta-comment / semantic note |

---

## 2. Phase 0 — Lexical Structure & Polyglot Canonicalization

Before recursive-descent parsing, `OmniParser::canonicalize_source` normalizes multi-paradigm surface syntax (indentation-delimited Python/Nim, brace-delimited C/Rust/Go/Java/JS/C#, and keyword-delimited Ruby/Lua) into a unified indentation-tracked line stream.

```ebnf
(* === Whitespace & Comments === *)
newline         = "\r\n" | "\n" ;
ws              = " " | "\t" ;

line_comment    = ( "#" | "//" | "--" ) , { any_char - newline } ;
block_comment   = "/*" , { any_char - "*/" } , "*/"
                | '"""' , { any_char - '"""' } , '"""'
                | "'''" , { any_char - "'''" } , "'''" ;

(* === Identifiers & Polyglot Paths === *)
ident_start     = ascii_alpha | "_" | "$" ;
ident_cont      = ascii_alnum | "_" | "$" ;
raw_ident       = ident_start , { ident_cont } ;
                  (* `tokenize_expr` also accepts non-ASCII UTF-8 alphanumeric identifiers *)

turbofish       = "::<" , type_arg_list , ">" ;
path_ident      = raw_ident , { "::" , raw_ident | turbofish } , [ "!" ] ;
                  (* trailing '!' absorbed only before '(' or '[' for Rust macros *)

(* === Numeric Literals === *)
int_lit         = hex_lit | bin_lit | oct_lit | dec_lit ;
hex_lit         = "0" , ( "x" | "X" ) , hex_digit , { hex_digit | "_" } ;
bin_lit         = "0" , ( "b" | "B" ) , ( "0" | "1" ) , { "0" | "1" | "_" } ;
oct_lit         = "0" , ( "o" | "O" ) , oct_digit , { oct_digit | "_" } ;
dec_lit         = digit , { digit | "_" } , [ int_suffix ] ;
int_suffix      = "u" | "U" | "l" | "L" | "ul" | "UL" | "ull" | "ULL"
                | "i32" | "i64" | "u32" | "u64" | "usize" | "isize" ;

float_lit       = digit , { digit | "_" } , "." , [ digit , { digit | "_" } ] , [ exponent ] , [ float_suffix ]
                | "." , digit , { digit | "_" } , [ exponent ] , [ float_suffix ]
                | digit , { digit | "_" } , exponent , [ float_suffix ]
                | digit , { digit | "_" } , float_suffix ;
exponent        = ( "e" | "E" ) , [ "+" | "-" ] , digit , { digit | "_" } ;
float_suffix    = "f" | "F" | "d" | "D" | "f32" | "f64" ;

(* === String & Character Literals === *)
str_prefix      = "f" | "F" | "r" | "R" | "b" | "B" ;
str_lit         = [ str_prefix ] , '"' , { str_char_dq | escape_seq } , '"'
                | [ str_prefix ] , "'" , { str_char_sq | escape_seq } , "'"
                | "`" , { any_char - "`" } , "`" ;

(* === Boolean & Null Sentinels === *)
bool_lit        = "true" | "True" | "false" | "False" ;
null_lit        = "None" | "null" | "nil" | "nullptr" | "NULL" ;

(* === Block & Statement Delimiters === *)
block_open      = ":" | "{" ;
stmt_end        = newline | ";" ;
```

### Canonicalization Rewrites (Pre-Parse Normalization)
1. **Increment / Decrement**: `x++` / `++x` → `x = x + 1`; `x--` / `--x` → `x = x - 1`.
2. **Negated & Postfix Conditionals (Ruby/Perl)**: `unless <cond>` → `if !(<cond>)`; `<stmt> if <cond>` → `if <cond>: <stmt>`; `<stmt> unless <cond>` → `if !(<cond>): <stmt>`.
3. **Lua Block Keywords**: Trailing `then` and `do` are stripped before header parsing; `end` closes the enclosing block.
4. **Brace Block Tracking**: `{` increments virtual indent; `}` closes the enclosing block.
5. **Semicolon Splitting**: Multiple `;`-separated statements on one line (outside quotes, `for`/`if`/`elif`/`elsif`/`else if` init headers, and dict literals) split into sequential statements.
6. **Multiline Continuation**: Unclosed `(`, `[`, `{` join subsequent lines before statement parsing.

---

## 3. Phase 1 — Compilation Unit & Top-Level Declarations

```ebnf
module          = { top_level_item } ;

top_level_item  = import_directive
                | extern_fn_decl
                | { annotation } , ( class_decl
                                   | struct_decl
                                   | interface_decl
                                   | enum_decl
                                   | impl_block
                                   | function_decl )
                | statement ;

(* === Polyglot Imports === *)
import_directive
                = "import" , [ eco_tag ] , module_spec , [ "as" , raw_ident ] , [ ";" ]
                | "import" , "(" , { str_lit , [ ";" ] } , ")"                 (* Go grouped import *)
                | "import" , "{" , import_list , "}" , "from" , str_lit , [ ";" ] (* JS/TS named import *)
                | "from" , module_spec , "import" , import_list , [ ";" ]
                | "#include" , ( "<" , header_path , ">" | '"' , header_path , '"' )
                | [ "pub" ] , "use" , rust_use_path , [ "as" , raw_ident ] , [ ";" ]
                | [ "pub" ] , "mod" , raw_ident , ";"
                | ( "const" | "let" | "var" ) , raw_ident , "=" , "require" , "(" , str_lit , ")" , [ ";" ]
                | "using" , dotted_ident , [ ";" ] ;

eco_tag         = "'python'" | '"python"' | "'c'" | '"c"' | "'js'" | '"js"'
                | "'rust'" | '"rust"' | "'go'" | '"go"' | "'java'" | '"java"'
                | "'csharp'" | '"csharp"' | "'lua'" | '"lua"' | "'zig'" | '"zig"' ;
module_spec     = str_lit | dotted_ident ;
import_list     = "*" | import_item , { "," , import_item } ;
import_item     = raw_ident , [ "as" , raw_ident ] ;

(* === Foreign / Target Extern Declarations === *)
extern_fn_decl  = ( "extern" , [ '"C"' | "'C'" ] | "declare" ) , "fn" ,
                  raw_ident , "(" , [ param_list ] , ")" , [ "->" , type_expr ] , [ ";" ]
                | "extern" , ( '"C"' | "'C'" ) , "{" , { extern_fn_sig } , "}" ;
extern_fn_sig   = "fn" , raw_ident , "(" , [ param_list ] , ")" , [ "->" , type_expr ] , [ ";" ] ;

(* === Annotations / Decorators === *)
annotation      = "@" , dotted_ident , [ "(" , [ arg_list ] , ")" ]
                | "#[" , raw_ident , [ "(" , [ arg_list ] , ")" ] , "]" ;

(* === Classes, Structs, Interfaces, Impl Blocks, Enums === *)
class_qualifier = "public" | "private" | "protected" | "internal" | "pub"
                | "abstract" | "virtual" | "override" | "inline"
                | "sealed" | "final" | "static" ;

class_decl      = [ template_prefix ] , { class_qualifier } , "class" , raw_ident ,
                  [ generic_params ] , [ inheritance_clause ] , block_open ,
                  { field_decl | function_decl | statement } ;

struct_decl     = { class_qualifier } , "struct" , raw_ident , [ generic_params ] ,
                  block_open , { field_decl | function_decl }
                | "type" , raw_ident , "struct" , "{" , { field_decl } , "}" ;

interface_decl  = { class_qualifier } , ( "interface" | "trait" ) , raw_ident ,
                  [ generic_params ] , block_open , { function_decl }
                | "type" , raw_ident , "interface" , "{" , { function_decl } , "}" ;

impl_block      = "impl" , [ generic_params ] , [ type_expr , "for" ] , raw_ident ,
                  block_open , { function_decl } ;

inheritance_clause
                = "(" , dotted_ident , { "," , dotted_ident } , ")"
                | ( "extends" | "implements" ) , dotted_ident , { ( "," | "implements" ) , dotted_ident }
                | ":" , dotted_ident , { "," , dotted_ident } ;

enum_decl       = [ "pub" , [ "(" , raw_ident , ")" ] ] , "enum" , raw_ident ,
                  block_open , { enum_variant } ;
enum_variant    = raw_ident , [ "(" , type_expr , ")" | "=" , int_lit ] , [ "," | ";" ] ;

field_decl      = [ class_qualifier ] , raw_ident , [ ":" , type_expr ] , [ "=" , expr ] , [ "," | ";" ]
                | [ class_qualifier ] , type_expr , raw_ident , [ "=" , expr ] , [ ";" ] ;

(* === Polyglot Functions & Methods === *)
fn_qualifier    = "public" | "private" | "protected" | "internal" | "export"
                | "default" | "unsafe" | "const" | "abstract" | "virtual"
                | "override" | "inline" | "sealed" | "open" | "suspend"
                | "pub" , [ "(" , raw_ident , ")" ] | "static" | "async" | "local" ;

fn_keyword      = "def" | "fn" | "fun" | "proc" | "function"
                | "func" , [ "(" , param_def , ")" ] (* Go method receiver *)
                | c_style_ret_type ;

function_decl   = { fn_qualifier } , fn_keyword , raw_ident , [ generic_params ] ,
                  "(" , [ param_list ] , ")" , [ fn_return_spec ] ,
                  ( block_open , { statement } | "=" , expr , [ ";" ] ) ;

fn_return_spec  = "->" , type_expr
                | ":" , type_expr
                | "::" , type_expr
                | "(" , type_list , ")"
                | type_expr ; (* Go trailing return type *)

param_list      = param_def , { "," , param_def } ;
param_def       = [ "*" | "**" ] , raw_ident , [ ":" , type_expr ] , [ "=" , expr ]
                | type_expr , raw_ident , [ "=" , expr ] ;

type_expr       = [ "*" | "&" , [ "mut" ] ] , dotted_ident , [ generic_params ] ,
                  { "*" | "[" , [ type_expr ] , "]" | "|" , type_expr } ;
generic_params  = "<" , type_expr , { "," , type_expr } , ">" ;
template_prefix = "template" , "<" , { any_char - ">" } , ">" ;
```

---

## 4. Phase 2 — Statements

Every statement parses into one of the `Statement` AST variants in `crates/omni_parser/src/lib.rs`:

```ebnf
statement       = tuple_unpack_stmt
                | chan_make_stmt
                | chan_send_stmt
                | chan_recv_stmt
                | list_init_stmt
                | map_init_stmt
                | list_append_stmt
                | index_set_stmt
                | assign_stmt
                | if_stmt
                | while_stmt
                | for_stmt
                | match_stmt
                | try_catch_stmt
                | with_stmt
                | print_stmt
                | return_stmt
                | mem_op_stmt
                | go_spawn_stmt
                | local_fn_stmt
                | concrete_stmt ;

(* === Assignments & Declarations === *)
decl_prefix     = "let" , [ "mut" ] | "const" | "var" | "val" | c_style_type ;

assign_stmt     = raw_ident , ":=" , expr , [ ";" ]                       (* GoScopedDeclaration *)
                | [ decl_prefix ] , dotted_ident , [ ":" , type_expr ] ,
                  assign_op , expr , [ ";" ] ;
assign_op       = "=" | "+=" | "-=" | "*=" | "/=" | "//=" | "%="
                | "&=" | "|=" | "^=" | "<<=" | ">>=" ;

tuple_unpack_stmt
                = [ decl_prefix ] , ( "(" , ident_list , ")" | ident_list ) ,
                  ( "=" | ":=" ) , expr , [ ";" ] ;
ident_list      = raw_ident , "," , raw_ident , { "," , raw_ident } ;

(* === Collections === *)
list_init_stmt  = [ decl_prefix ] , raw_ident , [ ":" , type_expr ] ,
                  ( "=" | ":=" ) , "[" , [ expr_list ] , "]" , [ ";" ] ;
map_init_stmt   = [ decl_prefix ] , raw_ident , [ ":" , type_expr ] ,
                  ( "=" | ":=" ) , "{" , [ map_entries ] , "}" , [ ";" ] ;
list_append_stmt
                = raw_ident , "." , ( "append" | "push" | "add" ) , "(" , expr , ")" , [ ";" ] ;
index_set_stmt  = raw_ident , "[" , expr , "]" , "=" , expr , [ ";" ] ;

(* === Control Flow === *)
if_stmt         = "if" , [ statement , ";" ] , expr , block_open , block ,
                  { ( "elif" | "elsif" | "else" , "if" ) , [ statement , ";" ] , expr , block_open , block } ,
                  [ "else" , block_open , block ] ;

while_stmt      = "while" , expr , block_open , block , [ "else" , block_open , block ] ;

for_stmt        = (* Python / Rust / JS / Kotlin iterable & range loops *)
                  "for" , [ for_var_prefix ] , for_target , ( "in" | "of" ) ,
                  ( "range" , "(" , expr , ")" | range_expr | expr ) , block_open , block ,
                  [ "else" , block_open , block ]
                | (* Parenthesized for-in / for-of / C++ range-for *)
                  "for" , "(" , [ for_var_prefix ] , for_target , ( "in" | "of" | ":" ) ,
                  ( "range" , "(" , expr , ")" | range_expr | expr ) , ")" , block_open , block ,
                  [ "else" , block_open , block ]
                | (* Go range loop *)
                  "for" , for_target , ":=" , "range" , expr , block_open , block ,
                  [ "else" , block_open , block ]
                | (* C / Go / Java / JS 3-clause for loop *)
                  "for" , [ "(" ] , [ statement ] , ";" , [ expr ] , ";" , [ statement ] , [ ")" ] ,
                  block_open , block ;

range_expr      = expr , ( ".." | "..=" ) , expr ;

for_var_prefix  = "int" | "let" | "var" | "val" | "const" | "auto" , [ "&" ] | "const" , "auto" , [ "&" ] ;
for_target      = [ "(" | "[" ] , raw_ident , [ "," , raw_ident ] , [ ")" | "]" ] ;

match_stmt      = ( "match" | "switch" ) , expr , block_open , { match_arm } ;
match_arm       = ( "case" , pattern , ":" | pattern , "=>" ) , ( statement | block ) ;

return_stmt     = "return" , [ expr ] , [ ";" ] ;

(* === Exceptions & Context Managers === *)
try_catch_stmt  = "try" , block_open , block ,
                  { ( "except" | "catch" ) , [ catch_spec ] , block_open , block } ,
                  [ "finally" , block_open , block ] ;
catch_spec      = "(" , [ type_expr ] , [ raw_ident ] , ")"
                | type_expr , [ "as" , raw_ident ] ;

with_stmt       = "with" , expr , [ "as" , raw_ident ] , block_open , block ;

(* === Concurrency (M:N Fibers & Channels) === *)
go_spawn_stmt   = ( "go" | "spawn" ) , expr , [ ";" ] ;

chan_make_stmt  = [ decl_prefix ] , raw_ident , ( "=" | ":=" ) ,
                  ( "make" , "(" , "chan" , type_expr , [ "," , int_lit ] , ")"
                  | ( "Channel" | "Chan" ) , "(" , [ int_lit ] , ")" ) , [ ";" ] ;
chan_send_stmt  = ( raw_ident , "<-" , expr
                  | raw_ident , "." , "send" , "(" , expr , ")" ) , [ ";" ] ;
chan_recv_stmt  = [ [ decl_prefix ] , raw_ident , ( "=" | ":=" ) ] ,
                  ( "<-" , raw_ident | raw_ident , "." , "recv" , "(" , ")" ) , [ ";" ] ;

(* === Memory Operations & Print === *)
mem_op_stmt     = [ "defer" ] , ( raw_ident , "=" , "alloc" , "(" , expr , ")"
                                | "free" , "(" , expr , ")"
                                | expr ) , [ ";" ] ;

print_stmt      = ( "print" | "println" , [ "!" ] | "WriteLine" | "Console.WriteLine"
                  | "console.log" | "fmt.Println" | "puts" | "printf"
                  | "System.out.println" | "System.out.print" ) ,
                  "(" , [ arg_list ] , ")" , [ ";" ] ;

(* === Local Functions & Fallback === *)
local_fn_stmt   = function_decl ;
concrete_stmt   = expr , [ ";" ] ;   (* bare calls, `break`, `continue`, `raise`/`throw`, or AI-synthesized intent *)
```

---

## 5. Phase 3 — Expressions & Pratt Precedence Table

Expressions are parsed by `PrattParser` (`OmniParser::parse_expr`) using the exact binding powers in `PolyglotLexicon` ([crates/omni_parser/src/lib.rs:5346-5382](file:///home/actes/projects/slop/omniscript/crates/omni_parser/src/lib.rs#L5346-L5382)), plus top-level walrus (`:=`) and lambda handling in `omni_codegen`.

### Operator Precedence & Associativity (Lowest → Highest)

| Priority | Operators | Kind | Binding Power `(lbp, rbp)` | Associativity |
| :---: | :--- | :--- | :---: | :--- |
| 0 | `lhs := rhs` *(in `eval_typed`)* | Infix (Walrus) | Top-level | Right |
| 1 | `c ? t : e`, `t if c else e` | Ternary | `(4, 3)` | Right |
| 2 | `\|>` | Infix (Pipe) | `(6, 7)` | Left |
| 3 | `\|\|`, `or` | Infix (Logical OR) | `(10, 11)` | Left |
| 4 | `&&`, `and` | Infix (Logical AND) | `(14, 15)` | Left |
| 5 | `not` | Prefix (Logical NOT) | `rbp = 18` | Right |
| 6 | `==`, `!=`, `===`, `!==`, `~=`, `<`, `<=`, `>`, `>=`, `is`, `is not`, `in`, `not in` | Infix (Comparison) | `(20, 21)` | Left |
| 7 | `\|` | Infix (Bitwise OR) | `(26, 27)` | Left |
| 8 | `^` | Infix (Bitwise XOR) | `(28, 29)` | Left |
| 9 | `&` | Infix (Bitwise AND) | `(30, 31)` | Left |
| 10 | `<<`, `>>`, `>>>` | Infix (Bit Shift) | `(36, 37)` | Left |
| 11 | `+`, `-` | Infix (Additive) | `(40, 41)` | Left |
| 12 | `*`, `/`, `//`, `%` | Infix (Multiplicative) | `(50, 51)` | Left |
| 13 | `as` | Infix (Type Cast) | `(55, 56)` | Left |
| 14 | `-`, `+`, `!`, `~`, `...` | Prefix (Unary / Spread) | `rbp = 60` | Right |
| 15 | `**` | Infix (Power) | `(66, 65)` | Right |
| 16 | `.`, `?.`, `[...]`, `[a:b:c]`, `[a..b]`, `[a..=b]`, `(...)` | Postfix (Member / Index / Slice / Call) | `lbp = 80` | Left |
| 17 | `new` | Prefix (Constructor) | `rbp = 85` | Right |

### Expression EBNF

```ebnf
expr            = walrus_expr | lambda_expr | ternary_expr ;

walrus_expr     = raw_ident , ":=" , expr ;   (* PEP 572 expression-position assignment *)

lambda_expr     = "lambda" , [ param_list ] , ":" , expr
                | "(" , [ param_list ] , ")" , "=>" , ( expr | "{" , block , "}" )
                | "|" , [ param_list ] , "|" , expr ;

ternary_expr    = pipe_expr , [ "?" , expr , ":" , ternary_expr
                              | "if" , pipe_expr , "else" , ternary_expr ] ;

pipe_expr       = or_expr , { "|>" , or_expr } ;
or_expr         = and_expr , { ( "||" | "or" ) , and_expr } ;
and_expr        = not_expr , { ( "&&" | "and" ) , not_expr } ;
not_expr        = "not" , not_expr | cmp_expr ;

cmp_expr        = bitor_expr , { cmp_op , bitor_expr } ;
cmp_op          = "==" | "!=" | "===" | "!==" | "~=" | "<" | "<=" | ">" | ">="
                | "is" , [ "not" ] | [ "not" ] , "in" ;

bitor_expr      = bitxor_expr , { "|" , bitxor_expr } ;
bitxor_expr     = bitand_expr , { "^" , bitand_expr } ;
bitand_expr     = shift_expr , { "&" , shift_expr } ;
shift_expr      = add_expr , { ( "<<" | ">>" | ">>>" ) , add_expr } ;
add_expr        = mul_expr , { ( "+" | "-" ) , mul_expr } ;
mul_expr        = cast_expr , { ( "*" | "/" | "//" | "%" ) , cast_expr } ;
cast_expr       = unary_expr , { "as" , type_expr } ;
unary_expr      = ( "-" | "+" | "!" | "~" | "..." ) , unary_expr | pow_expr ;
pow_expr        = postfix_expr , [ "**" , unary_expr ] ;

postfix_expr    = new_expr , { member_op | index_op | slice_op | call_op } ;
member_op       = ( "." | "?." ) , raw_ident ;
index_op        = "[" , expr , "]" ;
slice_op        = "[" , [ expr ] , ":" , [ expr ] , [ ":" , [ expr ] ] , "]"
                | "[" , [ expr ] , ( ".." | "..=" ) , [ expr ] , "]" ;
call_op         = "(" , [ arg_list ] , ")" ;
arg_list        = call_arg , { "," , call_arg } , [ "," ] ;
call_arg        = [ raw_ident , "=" ] , expr | ( "*" | "**" | "..." ) , expr ;

new_expr        = "new" , dotted_ident , [ generic_params ] , [ "(" , [ arg_list ] , ")" ]
                | primary_expr ;

primary_expr    = int_lit | float_lit | bool_lit | null_lit | str_lit | path_ident
                | "(" , [ expr_list ] , ")"            (* grouping, tuple, or generator comp *)
                | "[" , [ list_body ] , "]"            (* list literal, spread, or comprehension *)
                | "{" , [ map_entries | expr_list ] , "}" ; (* map/dict literal or set literal *)

list_body       = expr , "for" , for_target , "in" , expr , [ "if" , expr ]
                | list_elem , { "," , list_elem } , [ "," ] ;
list_elem       = [ "..." ] , expr ;
map_entries     = map_entry , { "," , map_entry } , [ "," ] ;
map_entry       = expr , ":" , expr ;
expr_list       = expr , { "," , expr } , [ "," ] ;
dotted_ident    = raw_ident , { "." , raw_ident } ;
```

---

## 6. Phase 4 — Core Semantic Contracts

Because OmniScript is a polyglot compiler targeting both desktop (`x86_64` / `aarch64` via Cranelift JIT & Clang AOT) and bare-metal Cortex-M (`RP2040` / `RP2350`), the following runtime/ABI semantics govern every lowered grammar production:

1. **Universal 64-Bit Value ABI**:
   - Compiled OmniScript functions (`@__omni_fn_*`) and methods (`@__omni_method_<Class>_<Method>`) pass arguments as 64-bit `i64` bit-patterns (with `f64` bitcast to `i64` and heap pointers `ptrtoint` to `i64`).
   - Reserved 64-bit sentinels:
     - `OMNI_NULL_SENTINEL = -581005069656919553` (`None` / `null` / `nil` / `nullptr` / `NULL`) — distinct from integer `0` and boolean `false`.
     - `OMNI_UNSET_SENTINEL = -581005069656919554` (omitted call argument → callee prologue substitutes parameter default).
2. **Dynamic Runtime Pointer Classification (`@__omni_ptr_kind`) & Virtual Dispatch**:
   - Untagged `i64` / `i8*` values are classified dynamically at runtime for polymorphic dispatch (`.get()`, `.append()`, `.lower()`, `isinstance()`, `hasattr()`, `len()`, `print()`):
     - `0`: scalar integer or null
     - `1`: `OmniSlice` (list / tuple / array / set)
     - `2`: `OmniMap` (dict / hash map)
     - `3`: `OmniChan` (buffered/unbuffered concurrency channel)
     - `4`: `OmniClosure` (callable closure)
     - `5`: `OmniObj` (heap-allocated class/struct instance with runtime `type_id` queried via `@__omni_obj_get_type`)
     - `6`: C string / `OmniStr`
   - Polymorphic method dispatch (`@__omni_vdispatch_*`) switches on `type_id` across all implementing classes, normalizing heterogeneous parameter arities by passing the maximum arity and forwarding exact per-class argument counts.
3. **Statement `:=` vs. Expression `:=` Disambiguation**:
   - **Statement position** (`count := 0`, `q, err := f()`, `for k, v := range m`, `if x := f(); x > 0`): parsed by `omni_parser` as a scoped declaration (`is_scoped_decl: true`) with full static type inference.
   - **Expression position** (`while (n := read()) is not None:`, `if (u := User("a")) is not None:`): pre-declared into the enclosing scope (`is_scoped: false`, matching PEP 572) with static slot type inference (`%struct.*`, `i8*`, `double`, or `i64`) before condition evaluation and evaluated inside `eval_typed` via `split_walrus_expr`.
4. **Deterministic Memory & Unwind (Perceus RC)**:
   - Zero garbage collector. Local slices, maps, channels, and RC objects register `CleanupOp` entries released on scope exit, `return`, `break`/`continue`, `defer`, and `try`/`catch` (`_setjmp`/`_longjmp`) unwind.
5. **Open-World AI Synthesis Boundary**:
   - Any statement or expression that does not deterministically match a declared symbol, universal runtime ABI, `extern fn` prelude, or drilled dependency enters the in-process GGUF synthesis engine (`<omni_ir_task>` + `<platform_abi>`).
   - If the expression cannot be proven against available evidence (and open inference is off), compilation fails closed with `[OMNIC SEMANTIC / LOWERING ERROR]`.

