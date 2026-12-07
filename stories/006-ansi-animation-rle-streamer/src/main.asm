bits 64
global _start

extern rle_encode
extern print_telemetry

section .bss
    buffer_size equ 4096
    buffer resb buffer_size
    output_buffer_size equ 8192
    output_buffer resb output_buffer_size

section .data
    arz_magic db 'ARZ0', 1   ; "ARZ0" + version 1 (5 bytes)
    arz_magic_len equ $ - arz_magic
    total_raw dq 0
    total_compressed dq 0

section .text
_start:
    ; Write ARZ header at beginning of stream
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, arz_magic
    mov rdx, arz_magic_len
    syscall

    add qword [total_compressed], arz_magic_len

.read_loop:
    mov rax, 0          ; sys_read
    mov rdi, 0          ; stdin
    mov rsi, buffer
    mov rdx, buffer_size
    syscall

    test rax, rax
    jle .done

    ; rax = bytes read
    add qword [total_raw], rax

    mov rsi, buffer
    mov rdx, rax
    mov rdi, output_buffer
    mov rcx, output_buffer_size
    call rle_encode

    ; rax = bytes written (from rle_encode)
    add qword [total_compressed], rax

    mov rdx, rax        ; bytes to write
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, output_buffer
    syscall

    jmp .read_loop

.done:
    mov rdi, [total_raw]
    mov rsi, [total_compressed]
    call print_telemetry

    mov rax, 60         ; sys_exit
    mov rdi, 0          ; exit code 0
    syscall
