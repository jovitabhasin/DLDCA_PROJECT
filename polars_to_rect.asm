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

polar_complx:
    polar_complx_name db 'c'
    polar_complx_pad db 7 dup(0)
    polar_complx_mag dq 10.0
    polar_complx_ang dq 0.0001

fmt db "%s => %f %f", 10, 0     ;
label_polar2rect db "Testing polars to rectangular",0
label_exp db "Testing exp",0
label_sin db "Testing sin",0
label_cos db "Testing cos",0

;;;;;;;;;;;;;
six dq 6.0
two dq 2.0
one dq 1.0
temp dq 0.0
;;;; Fill other constants needed 
zero dq 0.0
factorial_4 dq 24.0
factorial_5 dq 120.0
factorial_6 dq 720.0
factorial_7 dq 5040.0
;;;;;;;;;;;;;

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx,print_float
    global main

main:
    push rbp
    
    ; --- Test: Polar to Rectangular ---
    lea rdi, [polar_complx]         ; pointer to input polar struct
    lea rsi, [temp_cmplx]     ; pointer to output rect struct
    
    call polars_to_rect

    lea rdi, [label_polar2rect]
    lea rsi, [temp_cmplx]
    call print_cmplx          ; should show converted rectangular form

    ; --- Test: exp ---
    movups xmm0, [two]
    mov rdi, 0x6

    call exp

    movups [temp],xmm0 
    lea rdi, [label_exp]
    lea rsi , [temp]
    call print_float

    ; --- Test: sin ---
    movups xmm0, [two]

    call sin

    movups [temp],xmm0 
    lea rdi, [label_sin]
    lea rsi , [temp]
    call print_float

    ; --- Test: cos ---
    movups xmm0, [two]
    call cos

    movups [temp],xmm0 
    lea rdi, [label_cos]
    lea rsi , [temp]
    call print_float

    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FILL FUNCTIONS BELOW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
polars_to_rect:
;-------------------------------------------------
    push rbp

    push rdi
    push rsi
    push r8
    push r9

    movsd xmm0, [rdi + 16]
    call cos

    pop r9
    pop r8
    pop rsi
    pop rdi

    movq r8, xmm0

    push rdi
    push rsi
    push r8
    push r9

    movsd xmm0, [rdi + 16]
    call sin

    pop r9
    pop r8
    pop rsi
    pop rdi

    movq r9, xmm0

    movq xmm1, r8
    mulsd xmm1, [rdi + 8]
    movq [rsi + 8], xmm1
    movq xmm2, r9
    mulsd xmm2, [rdi + 8]
    movq [rsi + 16], xmm2
    
    pop rbp
    ret
exp:
    push rbp

    movsd xmm1, [one]
    mov rax, rdi
    mov rcx, 0
    jmp exp_loop

end_loop:

    movq xmm0, xmm1

    pop rbp
    ret

exp_loop:
;-------------------------------------------------
    cmp rcx, rax
    jge end_loop
    mulsd xmm1, xmm0
    inc rcx
    jmp exp_loop
sin:
    push rbp

    movsd xmm2, xmm0

    movsd xmm0, xmm2
    mov rdi, 3
    call exp
    movsd xmm3, [zero]
    subsd xmm3, xmm0
    divsd xmm3, [six] ; xmm3 = -exp(theta, 3)/6

    movsd xmm0, xmm2
    mov rdi, 5
    call exp
    movsd xmm4, xmm0
    divsd xmm4, [factorial_5] ; xmm2 = exp(theta, 5)/120


    movsd xmm0, xmm2
    mov rdi, 7
    call exp
    movsd xmm5, [zero]
    subsd xmm5, xmm0
    divsd xmm5, [factorial_7] ; xmm5 = -exp(theta, 7)/5040 

    movsd xmm0, xmm2
    addsd xmm0, xmm3
    addsd xmm0, xmm4
    addsd xmm0, xmm5

    pop rbp
    ret


cos:
    push rbp

    movsd xmm2, xmm0

    movsd xmm0, xmm2
    mov rdi, 2
    call exp
    movsd xmm3, [zero]
    subsd xmm3, xmm0
    divsd xmm3, [two] ; xmm3 = -exp(theta,2)/2


    movsd xmm0, xmm2
    mov rdi, 4
    call exp
    movsd xmm4, xmm0
    divsd xmm4, [factorial_4] ; xmm4 = exp(theta, 4)/24

    movsd xmm0, xmm2
    mov rdi, 6
    call exp
    movsd xmm5, [zero]
    subsd xmm5, xmm0
    divsd xmm5, [factorial_6] ; xmm5 = -exp(theta, 6)/720

    movsd xmm0, [one]
    addsd xmm0, xmm3
    addsd xmm0, xmm4
    addsd xmm0, xmm5

    pop rbp
    ret
;-------------------------------------------------
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CODE ENDS HERE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
