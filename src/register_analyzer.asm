section .data
value_a   dq 100
value_b   dq 250
value_c   dq 500
byte_data db 0x3A
word_data dw 0x1234

numbers   dq 10, 20, 30, 40, 50

bit_a     db 0x3C
bit_b     db 0x0F

section .bss
res_indirect    resq 1
res_indexed     resq 1
res_elem1       resq 1
res_elem2       resq 1
res_elem4       resq 1

res_and         resb 1
res_or          resb 1
res_xor         resb 1
res_not         resb 1

section .text
global main
main:
    mov rbp, rsp
    ;1. Part A. Task 1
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
    ;2. Part A.
    mov rax, rbx     ;register addressing
    mov rcx, 100     ;immediate addressing
    mov rdx, 0x1234  ;immediate addressing
    ;2. Part B.
    mov rax, [numbers]         ;direct memory addressing
    lea rbx, [numbers]         ;register indirect addressing
    mov rax, [rbx]
    mov [res_indirect], rax
    lea rbx, [numbers]         ;based-indexed addressing
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [res_indexed], rax
    lea rbx, [numbers]         ;base
    mov rax, [rbx + 8]         ;second element
    mov [res_elem1], rax
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8] ;third element
    mov [rel res_elem2], rax
    mov rax, [rbx + 32]        ;fifth element
    mov [rel res_elem4], rax
    ;3.
    mov rax, 25   ;zero flag
    sub rax, 25
    mov ax, 3     ;carry flag + sign flag
    sub ax, 5
    mov al, 127   ;overflow flag
    add al, 1
    ;4.
    mov al, [bit_a] ;and
    and al, [bit_b]
    mov [res_and], al
    mov al, [bit_a] ;or
    or al, [bit_b]
    mov [res_or], al
    mov al, [bit_a] ;xor
    xor al, [bit_b]
    mov [res_xor], al
    mov al, [bit_a] ;not
    not al
    mov [res_not], al
    
    xor rax, rax
    ret