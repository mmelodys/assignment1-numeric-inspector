section .data
    byte_value    db 0x2A
    word_value    dw 0x1234
    dword_value   dd 0x12345678
    qword_value   dq 0x1122334455667788

    first_number  dq 125
    second_number dq 8
    signed_number dq -37

    MULTIPLIER    equ 3

section .bss
    stored_byte    resq 1
    stored_word    resq 1
    stored_dword   resq 1
    stored_qword   resq 1
    stored_first   resq 1
    stored_second  resq 1

    res_add        resq 1
    res_sub        resq 1
    res_mul        resq 1
    res_div_quot   resq 1
    res_div_rem    resq 1
    res_signed_add resq 1

section .text
    global main

main:
    mov rbp, rsp

    movzx rax, byte [byte_value]
    mov [stored_byte], rax

    movzx rbx, word [word_value]
    mov [stored_word], rbx

    mov eax, dword [dword_value]
    mov [stored_dword], rax

    mov rcx, qword [qword_value]
    mov [stored_qword], rcx

    mov rdx, qword [first_number]
    mov [stored_first], rdx

    mov rsi, qword [second_number]
    mov [stored_second], rsi

    ; 125 + 8 = 133
    mov rax, [first_number]
    add rax, [second_number]
    mov [res_add], rax

    ; 125 - 8 = 117
    mov rax, [first_number]
    sub rax, [second_number]
    mov [res_sub], rax

    ; 125 * 8 = 1000
    mov rax, [first_number]
    imul rax, [second_number]
    mov [res_mul], rax

    ; 125 / 8 -> 15, rem 5
    xor rdx, rdx
    mov rax, [first_number]
    mov rbx, [second_number]
    div rbx
    mov [res_div_quot], rax
    mov [res_div_rem], rdx

    ; -37 + 8 = -29
    mov rax, [signed_number]
    add rax, [second_number]
    mov [res_signed_add], rax

    xor rax, rax
    ret
