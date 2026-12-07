bits 64
global print_telemetry

section .data
    hdr_msg db 10, "[ARZ Stream Summary]", 10, "  Raw size:    "
    hdr_msg_len equ $ - hdr_msg
    raw_unit db " bytes", 10, "  Compressed:  "
    raw_unit_len equ $ - raw_unit
    cmp_unit db " bytes", 10, "  Ratio:       "
    cmp_unit_len equ $ - cmp_unit
    ratio_unit db "%", 10
    ratio_unit_len equ $ - ratio_unit

section .text
; print_telemetry(uint64_t raw_bytes, uint64_t compressed_bytes)
; rdi = raw bytes, rsi = compressed bytes
print_telemetry:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13

    mov r12, rdi        ; raw
    mov r13, rsi        ; compressed

    ; Print header to stderr
    mov rax, 1
    mov rdi, 2
    mov rsi, hdr_msg
    mov rdx, hdr_msg_len
    syscall

    ; Print raw count
    mov rdi, r12
    call print_uint64

    ; Print raw label
    mov rax, 1
    mov rdi, 2
    mov rsi, raw_unit
    mov rdx, raw_unit_len
    syscall

    ; Print compressed count
    mov rdi, r13
    call print_uint64

    ; Print compressed label
    mov rax, 1
    mov rdi, 2
    mov rsi, cmp_unit
    mov rdx, cmp_unit_len
    syscall

    ; Calculate ratio percentage: (compressed * 100) / raw
    test r12, r12
    jz .zero_ratio

    mov rax, r13
    mov r8, 100
    mul r8
    div r12
    mov rdi, rax
    jmp .print_ratio_val

.zero_ratio:
    xor rdi, rdi

.print_ratio_val:
    call print_uint64

    ; Print percentage symbol
    mov rax, 1
    mov rdi, 2
    mov rsi, ratio_unit
    mov rdx, ratio_unit_len
    syscall

    pop r13
    pop r12
    pop rbx
    mov rsp, rbp
    pop rbp
    ret

print_uint64:
    push rbp
    mov rbp, rsp
    sub rsp, 32

    mov rax, rdi
    lea r8, [rbp - 1]
    mov byte [r8], 0
    mov r9, 10
    mov r10, 0

    test rax, rax
    jnz .conv

    dec r8
    mov byte [r8], '0'
    inc r10
    jmp .write

.conv:
    test rax, rax
    jz .write
    xor rdx, rdx
    div r9
    add dl, '0'
    dec r8
    mov [r8], dl
    inc r10
    jmp .conv

.write:
    mov rax, 1
    mov rdi, 2
    mov rsi, r8
    mov rdx, r10
    syscall

    mov rsp, rbp
    pop rbp
    ret
