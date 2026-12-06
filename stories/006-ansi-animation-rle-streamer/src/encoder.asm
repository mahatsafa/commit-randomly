bits 64
global rle_encode

extern ansi_match_and_emit

section .text
rle_encode:
    push rbp
    mov rbp, rsp

    mov r8, rsi         ; input ptr
    mov r9, rdx         ; input len
    mov r10, rdi        ; output ptr
    mov r11, rcx        ; output buffer size

    xor rax, rax        ; output count

    cmp r9, 0
    jz .done

    mov r12, 0          ; input idx
    mov r13, 0          ; run_len
    mov r14b, 0         ; prev_char

.main_loop:
    cmp r12, r9
    jae .emit_last      ; all input consumed

    ; Check for ANSI escape at input[r12]
    mov rsi, r8
    add rsi, r12
    mov rdx, r9
    sub rdx, r12        ; remaining input
    mov rdi, r10
    add rdi, rax        ; output ptr after current
    mov rcx, r11
    sub rcx, rax        ; output buffer left

    call ansi_match_and_emit

    cmp rax, 0
    je .no_ansi

    ; Flush current run if any
    cmp r13, 0
    je .emit_ansi

    mov dl, r14b
    cmp dl, 0x20
    jb .flush_single
    cmp dl, 0x7e
    ja .flush_single

    ; emit RLE run [count][char]
    mov r15, rax    ; save ansi_len
    mov rcx, rax
    add rcx, 2
    cmp rcx, r11
    ja .overflow

    mov [r10 + rax - r15], r13b ; may overlap with ansi, but we always flush before writing ansi
    mov [r10 + rax - r15 + 1], r14b
    add rax, 2
    jmp .emit_ansi2

.flush_single:
    mov r15, 0
.flush_loop:
    cmp r15, r13
    je .emit_ansi2
    mov [r10 + rax - r15 + r15], r14b
    inc r15
    jmp .flush_loop

.emit_ansi2:
    add r12, rax    ; advance input idx by ansi_len just written
    jmp .main_loop

.emit_ansi:
    add r12, rax
    jmp .main_loop

.no_ansi:
    ; Normal RLE logic
    mov bl, [r8 + r12]
    cmp r13, 0
    je .start_run

    cmp bl, r14b
    jne .emit_run

    inc r13
    cmp r13, 255
    jne .next_char

    ; run capped at 255
.emit_run:
    mov dl, r14b
    cmp dl, 0x20
    jb .emit_single
    cmp dl, 0x7e
    ja .emit_single

    mov rcx, rax
    add rcx, 2
    cmp rcx, r11
    ja .overflow

    mov [r10 + rax], r13b
    inc rax
    mov [r10 + rax], r14b
    inc rax
    mov r13, 1
    mov r14b, bl
    inc r12
    jmp .main_loop

.emit_single:
    mov rcx, r13
    mov r15, 0
.emit_single_loop:
    mov rdx, rax
    inc rdx
    cmp rdx, r11
    ja .overflow
    mov [r10 + rax], r14b
    inc rax
    inc r15
    cmp r15, rcx
    jne .emit_single_loop
    mov r13, 1
    mov r14b, bl
    inc r12
    jmp .main_loop

.start_run:
    mov r14b, bl
    mov r13, 1
    inc r12
    jmp .main_loop

.next_char:
    inc r12
    jmp .main_loop

.emit_last:
    cmp r13, 0
    je .done
    mov dl, r14b
    cmp dl, 0x20
    jb .emit_last_single
    cmp dl, 0x7e
    ja .emit_last_single

    mov rcx, rax
    add rcx, 2
    cmp rcx, r11
    ja .overflow

    mov [r10 + rax], r13b
    inc rax
    mov [r10 + rax], r14b
    inc rax
    jmp .done

.emit_last_single:
    mov rcx, r13
    mov r15, 0
.emit_last_single_loop:
    mov rdx, rax
    inc rdx
    cmp rdx, r11
    ja .overflow
    mov [r10 + rax], r14b
    inc rax
    inc r15
    cmp r15, rcx
    jne .emit_last_single_loop

.done:
    mov rsp, rbp
    pop rbp
    ret

.overflow:
    ; output buffer overflow: return 0
    xor rax, rax
    mov rsp, rbp
    pop rbp
    ret
