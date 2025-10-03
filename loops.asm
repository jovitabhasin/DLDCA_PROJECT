section .data
    buffer  db 20 dup(0)     ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num     resq 1     ; 64-bit integer

section .text
    global _start ; essentially just means start here


_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Take in number as input from user
    ; You can do this using read(0, input_buffer, size) syscall, syscall number for read is 0
    ; Make sure your input buffer is stored in rsi :)
    mov rax, 0 ; syscall number for read
    mov rdi, 0 ; first argument: read from stdin
    mov rsi, input_buf ; second argument : pointer to input_buf where data is stored
    mov rdx, 20 ; third argument : max no of bytes to read
    syscall
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; The below code simply converts input string to a number, don't worry about it
    mov rsi, input_buf  ; rsi points to buffer
    xor rax, rax        ; accumulator = 0

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .done1
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.done1:
    ; Now RAX contains the number entered

    ; Implement following C code:
    ; int a = 0;
    ; int b = 1;
    ; for (int i=0; i < n; i++) {
    ;     int c = a + b;
    ;     a = b;
    ;     b = c;
    ; }
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    sub rsp, 24 ; space for a, b, i
    mov rbx, 0 
    mov [rsp], rbx ; *(rsp) = a ; a = 0
    mov rbx, 1
    mov [rsp + 8], rbx ; *(rsp + 8) = b ; b = 1
    mov rbx, 0
    mov [rsp + 16], rbx ; *(rsp + 16) = i ; i = 0

.forBegin:
    mov rbx, [rsp + 16] ; rbx = i
    cmp rbx, rax ; compare i and n
    jge .forEnd ; end if i>=n
    mov r12, [rsp] ; r12 = a
    mov r13, [rsp + 8] ; r13 = b
    mov [rsp], r13 ; a = b
    add r13, r12 ; r13 = r13 + r12 = b + a
    mov [rsp + 8], r13 ; b = b + a
    inc rbx ; i = i + 1
    mov [rsp + 16], rbx ; *(rsp + 16) = i
    jmp .forBegin
.forEnd:
    mov rax, [rsp] ; rax = a ; it is the result
    add rsp, 24 ; freeing the memory
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Print the result
    ; C code is:
    ; i = 19
    ; while (a > 0) {
    ;   buff[i] = a % 10 + '0'; Note you must access only the lower 8 bits of your register storing a here :) for example, for rdx, lower 8 bits are stored in dl
    ;   a /= 10;
    ;   i--;
    ; }
    ; write(1, buff + i + 1, 19 - i); 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; START OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov rbx, 19 ; rbx = i
    mov r15, rax ; r15 = a
.while_start:
    cmp r15, 0 ; compare a and 0
    jle .while_end ; end if a<=0
    xor rdx, rdx ; rdx = 0
    mov rax, r15 ; rax = a
    mov rcx, 10 ; rcx = 10
    div rcx ; rax = rax/10 ; rdx = rax%10
    add dl, '0' ; add '0' to lower 8 bits of remainder rdx to convert to ascii
    mov byte [buffer + rbx], dl ; store dl in buffer+rbx
    mov r15, rax ; r15 = a/10
    dec rbx ; i--
    jmp .while_start
.while_end:
    mov rax, 1 ; syscall number for write     
    mov rdi, 1 ; print to stdout    
    mov rsi, buffer  ; pointer to the buffer string   
    add rsi, rbx ; rsi = rsi + rbx -> buffer = buffer + i
    inc rsi ; buffer = buffer + 1
    mov rdx, 19 ; write max 19 bytes
    sub rdx, rbx ; max no of bytes = 19 - i      
    syscall
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; END OF YOUR CODE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov rax, 60              ; syscall: exit
    xor rdi, rdi             ; exit code 0
    syscall
