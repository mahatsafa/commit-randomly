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

    ; emit RLE run [len][char], len = 1..127, char printable
    cmp r13, 127
    jbe .emit_rle_before_ansi
    mov rcx, r13

.split_rle_before_ansi:
    cmp rcx, 0
    je .emit_ansi
    mov rdx, rcx
    cmp rdx, 127
    jbe .emit_rle_chunk
    mov dl, 127
    mov [r10 + rax], dl
    inc rax
    mov [r10 + rax], r14b
    inc rax
    sub rcx, 127
    jmp .split_rle_before_ansi
.emit_rle_chunk:
    mov [r10 + rax], dl
    inc rax
    mov [r10 + rax], r14b
    inc rax
    mov rcx, 0
    jmp .emit_ansi

.emit_rle_before_ansi:
    mov [r10 + rax], r13b
    inc rax
    mov [r10 + rax], r14b
    inc rax
    jmp .emit_ansi

.flush_single:
    mov r15, 0
.flush_loop:
    cmp r15, r13
    je .emit_ansi
    mov [r10 + rax], r14b
    inc rax
    inc r15
    jmp .flush_loop

.emit_ansi:
    ; Write ANSI block: [0x80 | len][ansi-bytes...]
    ; rax = ansi_len, rdi = outptr (after current rax), rcx=output left
    mov r15, rax        ; ansi_len from call
    cmp r15, 127
    ja .ansi_too_long   ; (should never happen with these escapes)

    ; Need 1 (header) + ansi_len space
    mov rdx, rax
    add rdx, 1
    add rdx, rax        ; rdx = rax*2+1, but should be rax+1
    mov rdx, r15
    add rdx, 1          ; rdx = ansi_len + 1
    mov rcx, rax
    add rcx, rdx
    cmp rcx, r11
    ja .overflow

    ; Write header
    mov r8b, 0x80
    or r8b, r15b
    mov [r10 + rax], r8b

    ; Copy ansi bytes
    mov rsi, rdi         ; rdi points to where ansi_match_and_emit wrote payload
    mov rdi, r10
    add rdi, rax
    inc rdi              ; after header
    mov rcx, r15
    test rcx, rcx
    jz .post_ansi_emit
    rep movsb

.post_ansi_emit:
    add rax, r15
    inc rax              ; +1 for header

    mov r13, 0
    mov r14b, 0
    add r12, r15
    inc r12              ; skip ESC
    jmp .main_loop

.ansi_too_long:
    ; Overflow: skip, treat as literal bytes
    add r12, r15
    jmp .main_loop

.no_ansi:
    ; Normal RLE logic
    mov bl, [r8 + r12]
    cmp r13, 0
    je .start_run

    cmp bl, r14b
    jne .emit_run

    inc r13
    cmp r13, 127
    jne .next_char

    ; run capped at 127 per token
.emit_run:
    mov dl, r14b
    cmp dl, 0x20
    jb .emit_single
    cmp dl, 0x7e
    ja .emit_single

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

    cmp r13, 127
    jbe .emit_last_rle
    mov rcx, r13

.split_rle_last:
    cmp rcx, 0
    je .done
    mov rdx, rcx
    cmp rdx, 127
    jbe .emit_last_rle_chunk
    mov dl, 127
    mov [r10 + rax], dl
    inc rax
    mov [r10 + rax], r14b
    inc rax
    sub rcx, 127
    jmp .split_rle_last
.emit_last_rle_chunk:
    mov [r10 + rax], dl
    inc rax
    mov [r10 + rax], r14b
    inc rax
    mov rcx, 0
    jmp .done

.emit_last_rle:
    mov [r10 + rax], r13b
    inc rax
    mov [r10 + rax], r14b
    inc rax
    jmp .done

.emit_last_single:
    mov rcx, r13
    mov r15, 0
.emit_last_single_loop:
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
