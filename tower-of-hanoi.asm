section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print an arbitary number stored in rax
    push rbp
    push rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov rbx, 19 ; index from end
    mov r12, rax ; r12 = rax

    cmp rax, 0 ; compare rax and 0
    jne .numToStr ; if rax not 0 then jump to numToStr
    mov byte [buffer + 19], '0' ; rax is zero so buffer will have only '0'
    mov rbx, 18 ; index moves to 18
    jmp .print 

.numToStr:
    xor rdx, rdx ; rdx = 0
    mov rax, r12 ; rax = r12 (the arbitrary number)
    mov rcx, 10 ; rcx = 10
    div rcx ; rax = rax/10 ; rdx = rax%10
    add dl, '0' ; add '0' to lower 8 bits of remainder rdx to convert to ascii
    mov byte [buffer + rbx], dl ; store dl in [buffer + rbx]
    mov r12, rax ; r12 = rax
    dec rbx ; rbx-- -> index--
    cmp rax, 0 ; compare rax and 0
    jne .numToStr ; if rax not zero then continue with loop

.print:
    mov rax, 1 ; syscall no for write
    mov rdi, 1 ; print to stdout
    mov rsi, buffer ; pointer to buffer
    add rsi, rbx ; buffer = buffer + i
    inc rsi ; rsi++
    mov rdx, 19 ; rdx = 19
    sub rdx, rbx ; rdx = 19 - i
    syscall

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rsp
    pop rbp
    ret ; return to wherever the function was called
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi
    push rbp
    push rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rax ; r12 = rax (first address)
    mov r13, rdi ; r13 = rdi (second address)

    mov rax, 1 ; syscall no for write
    mov rdi, 1 ; print to stdout
    mov rsi, from_str ; pointer to from_str
    mov rdx, from_len ; write max from_len bytes
    syscall 

    mov rax, 1 ; syscall no for write
    mov rdi, 1 ; print to stdout
    mov rsi, r12 ; pointer to first string
    mov rdx, 1 ; write one byte (because 'A', 'B', 'C' are one byte strings)
    syscall

    mov rax, 1 ; syscall no for write
    mov rdi, 1 ; print to stdout
    mov rsi, to_str ; pointer to to_string
    mov rdx, to_len ; write max to_len bytes
    syscall

    mov rax, 1 ; syscall no for write
    mov rdi, 1 ; print to stdout
    mov rsi, r13 ; pointer to second string
    mov rdx, 1 ; write one byte
    syscall

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rsp
    pop rbp
    ret ; return to wherever the function is called
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
hanoi:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }
    push rbp
    push rsp
    push rbx
    push r12
    push r13
    push r14
    push r15  

    mov rbx, rdi ; rbx = n
    mov r12, rsi ; r12 = from
    mov r13, rdx ; r13 = to
    mov r14, rcx ; r14 = aux

    cmp rbx, 1 ; compare n and 1
    jne .recursion ; if n not 1 then recurse
    mov rax, 1 ; syscall write
    mov rdi, 1 ; stdout
    mov rsi, shifted_disk ; pointer to shifted_disk
    mov rdx, shifted_len ; max shifted_len bytes
    syscall

    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11

    mov rax, 1 ; move 1 into rax for printNum to print
    call printNum

    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11

    mov rax, r12 ; rax = from
    mov rdi, r13 ; rdi = to
    call printFromAndTo

    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    mov rax, 1 ; syscall write
    mov rdi, 1 ; print to stdout
    mov rsi, newline ; pointer to newline
    mov rdx, 1 ; one byte
    syscall

    jmp .end_hanoi ; return

.recursion:
    mov rdi, rbx ; rdi = n
    dec rdi ; rdi = n-1
    mov rsi, r12 ; rsi = from
    mov rdx, r14 ; rdx = aux
    mov rcx, r13 ; rcx = to
    call hanoi

    mov rax, 1 ; syscall write
    mov rdi, 1 ; print to stdout
    mov rsi, shifted_disk ; pointer to shifted_disk
    mov rdx, shifted_len ; max shifted_len bytes
    syscall

    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11

    mov rax, rbx ; rax = n
    call printNum ; print n

    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    push rdi
    push rsi
    push rdx
    push rcx
    push r8
    push r9
    push r10
    push r11 

    mov rax, r12 ; rax = from
    mov rdi, r13 ; rdi = to
    call printFromAndTo

    pop r11
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    pop rsi
    pop rdi

    mov rax, 1 ; syscall write
    mov rdi, 1 ; stdout
    mov rsi, newline ; pointer to newline
    mov rdx, 1 ; one byte
    syscall

    mov rdi, rbx ; rdi = n
    dec rdi ; rdi = n-1
    mov rsi, r14 ; rsi = aux
    mov rdx, r13 ; rdx = to
    mov rcx, r12 ; rcx = from
    call hanoi

.end_hanoi:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rsp
    pop rbp
    ret ; return to wherever the function was called
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')
    mov rax, 0 ; syscall read
    mov rdi, 0 ; read from stdin
    mov rsi, input_buf ; pointer to input_buf
    mov rdx, 20 ; read max 20 bytes
    syscall

    mov rsi, input_buf ; rsi points to input_buf
    xor rax, rax ; rax = 0
    xor rcx, rcx ; rcx = 0
.convert_input:
    movzx rdx, byte [rsi + rcx] ; move a byte at rsi+rcx to rdx
    cmp rdx, 10      ; compare rdx and newline
    je .done ; done if equal
    
    sub rdx, '0' ; rdx to integer
    imul rax, 10 ; rax*=10
    add rax, rdx ; rax+=rdx
    inc rcx ; rcx++
    jmp .convert_input

.done:
    mov rdi, rax    ; rdi = num
    mov rsi, a_rod  ; rsi = 'A' 
    mov rdx, b_rod  ; rdx = 'B'
    mov rcx, c_rod  ; rcx = 'C'
    call hanoi

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall
