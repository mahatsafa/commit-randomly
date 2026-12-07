bits 64
global decoder_main

section .bss
    inbufsize  equ 4096
    outbufsize equ 8192
    inbuf  resb inbufsize
    outbuf resb outbufsize

section .data
    arz_magic db 'ARZ0', 1
    arz_magic_len equ $ - arz_magic

    ; Timespec for nanosleep (100 ms)
    timespec dq 0                ; tv_sec  (uint64_t)
    dq 100000000                 ; tv_nsec (uint64_t), 100 ms = 100_000_000 ns

section .text

; decoder_main: Minimal test entry (ELF), reads ARZ stdin, decodes to stdout
decoder_main:
    ; Validate header
    mov rax, 0          ; sys_read
    mov rdi, 0          ; stdin
    mov rsi, inbuf
    mov rdx, arz_magic_len
    syscall
    cmp rax, arz_magic_len
    jne .fail
    mov rsi, inbuf
    mov rdi, arz_magic
    mov rcx, arz_magic_len
    repe cmpsb           ; verify
    jne .fail

    ; Main decode loop: read, decode, write out
.decode_loop:
    mov rax, 0          ; sys_read
    mov rdi, 0
    mov rsi, inbuf
    mov rdx, inbufsize
    syscall
    test rax, rax
    jle .exit

    mov rsi, inbuf      ; input buffer
    mov rdx, rax        ; bytes read
    mov rdi, outbuf     ; output buffer
    mov rcx, outbufsize
    call arz_decode_with_frames

    ; rax = bytes decoded
    mov rdx, rax
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, outbuf
    syscall
    jmp .decode_loop

.fail:
    mov rax, 1          ; sys_write
    mov rdi, 2          ; stderr
    mov rsi, failmsg
    mov rdx, failmsg_len
    syscall
    mov rax, 60
    mov rdi, 1
    syscall

.exit:
    mov rax, 60
    xor rdi, rdi
    syscall

failmsg db "ARZ decode: invalid header", 10
failmsg_len equ $-failmsg

; void arz_decode_with_frames(uint8_t *in, size_t inlen, uint8_t *out, size_t outlen)
; returns rax = bytes written (may be 0 if frame only triggers delay)
; Recognizes 0xFF as a frame delimiter and triggers nanosleep between frames.
; All other bytes dispatched to arz_decode, except frame delimiter is not output.

global arz_decode_with_frames
arz_decode_with_frames:
    push rbp
    mov rbp, rsp

    mov r8, rsi     ; inptr
    mov r9, rdx     ; inlen
    mov r10, rdi    ; outptr
    mov r11, rcx    ; outlen

    xor rax, rax    ; bytes written
    mov r12, 0      ; inidx
    mov r13, 0      ; outidx

.next_token:
    cmp r12, r9
    jae .done

    mov bl, [r8 + r12]
    cmp bl, 0xFF
    jne .not_frame

    ; Frame delimiter: sleep, skip output, advance
    mov rax, 35         ; sys_nanosleep
    lea rdi, [rel timespec]
    mov rsi, 0
    syscall

    inc r12
    jmp .next_token

.not_frame:
    ; Process normal tokens in a contiguous subbuffer
    ; Seek until next 0xFF or end
    mov r14, r12
.find_end:
    cmp r14, r9
    jae .sub_decode
    mov cl, [r8 + r14]
    cmp cl, 0xFF
    je .sub_decode
    inc r14
    jmp .find_end

.sub_decode:
    mov rsi, r8
    add rsi, r12
    mov rdx, r14
    sub rdx, r12         ; sublen
    mov rdi, r10
    add rdi, r13
    mov rcx, r11
    sub rcx, r13
    call arz_decode

    ; Add bytes written (rax) to outidx
    add r13, rax
    mov r12, r14
    jmp .next_token

.done:
    mov rax, r13
    mov rsp, rbp
    pop rbp
    ret

; void arz_decode(uint8_t *in, size_t inlen, uint8_t *out, size_t outlen)
; returns rax = bytes written
; Format:
;   [len][byte] for RLE, where 0x01..0x7f = len, byte = printable (0x20-0x7e)
;   [byte] for literal (non-printable)
;   [0x80|len][ansi-bytes...] = passthrough ANSI, len=1..127
global arz_decode
arz_decode:
    push rbp
    mov rbp, rsp

    mov r8, rsi     ; inptr
    mov r9, rdx     ; inlen
    mov r10, rdi    ; outptr
    mov r11, rcx    ; outlen

    xor rax, rax    ; bytes written
    mov r12, 0      ; inidx
    mov r13, 0      ; outidx

.main_loop:
    cmp r12, r9
    jae .done

    ; Next token
    mov bl, [r8 + r12]
    test bl, 0x80
    jz .check_printable

    ; ANSI passthrough: high bit set, low 7 bits = length
    mov cl, bl
    and cl, 0x7f
    cmp cl, 0
    je .inc_in             ; corrupt input: skip
    cmp cl, 127
    ja .inc_in             ; corrupt input: skip

    ; Bounds check
    mov rdx, r13
    add rdx, rcx           ; outidx + len
    cmp rdx, r11
    ja .done               ; would overflow
    mov rdx, r12
    add rdx, 1
    add rdx, rcx           ; inidx + 1 + len
    cmp rdx, r9
    ja .done

    ; Copy ANSI literal
    mov rsi, r8
    add rsi, r12
    inc rsi                ; skip header
    mov rdi, r10
    add rdi, r13
    mov rdx, rcx
    rep movsb

    add r13, rcx
    add r12, rcx
    inc r12
    jmp .main_loop

.check_printable:
    cmp bl, 0x01
    jb .literal
    cmp bl, 0x7f
    ja .literal

    ; RLE run
    mov dl, [r8 + r12 + 1]
    cmp dl, 0x20
    jb .literal   ; not a printable, treat as literal
    cmp dl, 0x7e
    ja .literal

    ; Replicate dl, bl times
    mov rcx, r13
    add rcx, rbx
    cmp rcx, r11
    ja .done
    mov rcx, rbx
    mov rdi, r10
    add rdi, r13
    mov al, dl
    mov rsi, rdi
.rle_loop:
    mov [rdi], al
    inc rdi
    loop .rle_loop

    add r13, rbx
    add r12, 2
    jmp .main_loop

.literal:
    ; Write literal
    cmp r13, r11
    jae .done
    mov al, [r8 + r12]
    mov [r10 + r13], al
    inc r13
    inc r12
    jmp .main_loop

.inc_in:
    inc r12
    jmp .main_loop

.done:
    mov rax, r13
    mov rsp, rbp
    pop rbp
    ret
