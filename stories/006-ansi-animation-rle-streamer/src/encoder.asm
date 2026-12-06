bits 64
global rle_encode

; rle_encode:
;   in:  rsi = input buffer, rdx = input length
;        rdi = output buffer, rcx = output buffer size
;   out: rax = output bytes written
; Minimal RLE: [count:1][char:1] for runs (count 1..255)
; Only printable chars (0x20-0x7e) are encoded - others are copied as singletons.
; Will not overrun output buffer. Returns 0 if not enough space.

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

    mov r12b, byte [r8]     ; prev_char
    mov r13, 1              ; run_len

    mov r14, 1              ; idx = 1

.loop:
    cmp r14, r9             ; done?
    jge .emit_last

    mov bl, [r8 + r14]
    cmp bl, r12b
    jne .emit_run

    inc r13
    cmp r13, 255
    jne .next

    ; run capped at 255
.emit_run:
    ; emit run: [count][char]
    ; Only encode as run if it's printable (0x20-0x7e), else emit singles
    mov dl, r12b
    cmp dl, 0x20
    jb .emit_single
    cmp dl, 0x7e
    ja .emit_single

    ; emit run [count][char]
    mov rcx, rax
    add rcx, 2
    cmp rcx, r11
    ja .overflow        ; would exceed output buffer

    mov [r10 + rax], r13b
    inc rax
    mov [r10 + rax], r12b
    inc rax
    jmp .run_reset

.emit_single:
    ; emit single bytes (not encoded)
    mov rcx, r13
    mov r15, 0
.emit_single_loop:
    mov rdx, rax
    inc rdx
    cmp rdx, r11
    ja .overflow
    mov [r10 + rax], r12b
    inc rax
    inc r15
    cmp r15, rcx
    jne .emit_single_loop

.run_reset:
    mov r12b, bl
    mov r13, 1
    inc r14
    jmp .loop

.next:
    inc r14
    jmp .loop

.emit_last:
    ; emit the last collected char(s)
    mov dl, r12b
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
    mov [r10 + rax], r12b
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
    mov [r10 + rax], r12b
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
