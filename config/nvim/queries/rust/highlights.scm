; ============================================================
; lwrust
; ============================================================

; ====================
; lwrust_import_asterisk
; ====================
(use_wildcard "*" @lwrust_import_asterisk)

; ====================
; lwrust_import_keyword
; ====================
"use" @lwrust_import_keyword

; ====================
; lwrust_attribute_inner
; ====================
; Set priority 130 to fix minor issue when loading lsp
((inner_attribute_item) @lwrust_attribute_inner (#set! priority 130))

; ====================
; lwrust_attribute_outer
; ====================
; Set priority 130 to fix minor issue when loading lsp
((attribute_item) @lwrust_attribute_outer (#set! priority 130))

; ====================
; lwrust_field_ref
; ====================
(field_declaration name: (field_identifier) @lwrust_field_ref)

; ====================
; lwrust_lifetime_identifier
; ====================
(lifetime (identifier) @lwrust_lifetime_identifier)

; ============================================================
; lw
; ============================================================

; ====================
; lw_literal
; ====================
[
 (boolean_literal)
 (integer_literal)
 (float_literal)
] @lw_literal
(string_literal (escape_sequence) @lw_literal)

; ====================
; lw_string
; ====================
((char_literal) @lw_string (#set! priority 90))
((string_literal) @lw_string (#set! priority 90))
((raw_string_literal) @lw_string (#set! priority 90))

; ====================
; lw_null
; ====================

; ====================
; lw_function_declaration
; ====================

; ====================
; lw_comment
; ====================
(line_comment) @lw_comment
(block_comment) @lw_comment

; ====================
; lw_keyword
; ====================
; nvim --headless -c "lua print(vim.inspect(vim.treesitter.language.inspect('rust')))" -c "q" 2>&1 | grep -o '"[^"]*"' | sort -u
(self) @lw_keyword
(super) @lw_keyword
(crate) @lw_keyword
(mutable_specifier) @lw_keyword
(primitive_type) @lw_keyword
(never_type) @lw_keyword
((type_identifier) @lw_keyword
 (#eq? @lw_keyword "Self"))
[
 "as"
 "async"
 "await"
 "break"
 "const"
 "continue"
 "default"
 "dyn"
 "else"
 "enum"
 "extern"
 "fn"
 "for"
 "gen"
 "if"
 "impl"
 "in"
 "let"
 "loop"
 "match"
 "mod"
 "move"
 "pub"
 "raw"
 "ref"
 "return"
 "static"
 "struct"
 "trait"
 "try"
 "type"
 "union"
 "unsafe"
 "where"
 "while"
 "yield"
] @lw_keyword
