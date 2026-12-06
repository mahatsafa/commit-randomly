bits 64
global _start

extern rle_encode

section .bss
    buffer_size equ 4096
    buffer resb buffer_size
    output_buffer_size equ 8192
    output_buffer resb output_buffer_size

section .text
_start:
.read_loop:
    mov rax, 0          ; sys_read
    mov rdi, 0          ; stdin
    mov rsi, buffer
    mov rdx, buffer_size
    syscall

    test rax, rax
    jle .done

    ; rax = bytes read
    mov rsi, buffer
    mov rdx, rax
    mov rdi, output_buffer
    mov rcx, output_buffer_size
    call rle_encode

    ; rax = bytes written (from rle_encode)
    mov rdx, rax        ; bytes to write
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, output_buffer
    syscall

    jmp .read_loop

.done:
    mov rax, 60         ; sys_exit
    mov rdi, 0          ; exit code 0
    syscall
