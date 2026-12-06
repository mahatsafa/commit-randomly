bits 64
global ansi_match_and_emit

; ansi_match_and_emit:
;   in:  rsi = input buffer ptr (start of ESC)
;        rdx = max len to search
;        rdi = output buffer ptr
;        rcx = output buffer size
;   out: rax = bytes matched/copied (0 = not a known ANSI code, >0 = length of escape written)
; Detects and copies ANSI SGR/CSI escape (e.g. "\x1b[31m") and similar.
; Only handles CSI SGR and some common term codes ([...m, [...K, [...H, etc), to be extended.
; Never overruns output buffer.

section .text
ansi_match_and_emit:
    push rbp
    mov rbp, rsp

    cmp rdx, 2
    jb .no_match

    mov al, [rsi]
    cmp al, 0x1b            ; ESC
    jne .no_match
    mov al, [rsi+1]
    cmp al, '['
    jne .no_match

    ; Parse until we hit a terminating letter (m, K, H, J, etc), or maxlen
    ; ANSI CSI: ESC [ ... <final>
    ; <final> in 0x40-0x7e (see ECMA-48)
    mov r8, 2               ; current offset
.find_final:
    cmp r8, rdx
    jae .no_match

    mov al, [rsi + r8]
    cmp al, 0x40
    jb .next
    cmp al, 0x7e
    ja .next

    ; Found final
    mov r9, r8
    inc r9                  ; escape len = r9

    ; Check space in output
    mov r10, rcx
    sub r10, r9
    js .no_match

    ; Copy r9 bytes
    mov r11, 0
.copy_loop:
    cmp r11, r9
    je .done
    mov al, [rsi + r11]
    mov [rdi + r11], al
    inc r11
    jmp .copy_loop

.done:
    mov rax, r9
    mov rsp, rbp
    pop rbp
    ret

.next:
    inc r8
    cmp r8, rdx
    jb .find_final
    jmp .no_match

.no_match:
    xor rax, rax
    mov rsp, rbp
    pop rbp
    ret
