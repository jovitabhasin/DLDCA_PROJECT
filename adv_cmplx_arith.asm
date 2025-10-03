section .data

complex1:
    complex1_name db 'a'
    complex1_pad  db 7 dup(0)  
    complex1_real dq 1.0
    complex1_img  dq 2.5

complex2:
    complex2_name db 'b'
    complex2_pad  db 7 dup(0)  
    complex2_real dq 3.5
    complex2_img  dq 4.0

label_recip db "Testing Reciprocal", 0

minus_one dq -1.0

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx
    global main,recip_cmplx

main:
    push rbp

    ; --- Test: Reciprocal ---
    lea rdi, [complex1]
    lea rsi, [temp_cmplx]
    call recip_cmplx
    lea rdi, [label_recip]
    lea rsi, [temp_cmplx]
    call print_cmplx  ; Reciprocal of (1 + 2.5i) = (0.137931 -0.344828i)


    pop rbp
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall

recip_cmplx:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to input two addresses of complex numbers find reciprocal of the complex at the first address and 
; write the result into the second address (source1,destination) => write (1/source1) into destination
    push rbp
    push r12
    movsd xmm0, [rdi + 8] ; xmm0 = real
    movsd xmm1, [rdi + 16] ; xmm1 = img
    movsd xmm2, xmm0 ; xmm2 = real
    movsd xmm3, xmm1 ; xmm3 = img
    mulsd xmm2, xmm2 ; xmm2 = real^2
    mulsd xmm3, xmm3 ; xmm3 = img^2
    addsd xmm2, xmm3 ; xmm2 = real^2 + img^2
    divsd xmm0, xmm2
    divsd xmm1, xmm2
    mulsd xmm1, [minus_one]
    movsd [rsi + 8], xmm0
    movsd [rsi + 16], xmm1
    pop r12
    pop rbp
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
