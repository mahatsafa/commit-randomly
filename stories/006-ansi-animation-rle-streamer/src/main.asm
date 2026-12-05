bits 64
global _start

section .bss
    buffer_size equ 4096
    buffer resb buffer_size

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

    mov rdx, rax        ; bytes to write
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, buffer
    syscall

    jmp .read_loop

.done:
    mov rax, 60         ; sys_exit
    mov rdi, 0          ; exit code 0
    syscall
