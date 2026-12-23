section .data
value_a   dq 100
value_b   dq 250
value_c   dq 500
byte_data db 0x3A
word_data dw 0x1234

section .text
global main
main:
    mov rbp, rsp
    ;Part A. Task 1
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]
    ;Task 2
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD
    xor rax, rax
    ret