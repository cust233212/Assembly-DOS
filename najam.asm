[org 0x100] ; Standard COM file setup

start:
 jmp main ; Jump over data to start the code
 ; DATA SECTION:
 ; We used a mix of cases to prove the logic works both ways.

 my_text: db 'PaKiStAn'
 length: dw 8

main:
 ;INITIALIZATION
 mov bx, my_text ; Point BX to the start of the string
 mov cx, [length] ; Set loop counter to 8
process_loop:
 mov al, [bx] ; Get the character from memory

call swap_case ; Go to the logic function
 mov [bx], al ; Put the changed character back in memory

 ;NEXT ITERATION
 inc bx ; Move pointer to the next letter

dec cx ; Decrease the counter
 jnz process_loop ; If counter is not 0 loop again
 ;FINISH
 mov ax, 0x4c00 ; Return to DOS
 int 0x21
; SUBROUTINE
swap_case:
 push dx ; Save DX on the stack
 ; XOR with 0x20 (0010 0000) flips the 6th bit.
 ; This turns 'A'(41) to 'a'(61) and vice versa.
 xor al, 0x20
 pop dx ; Restore DX
 ret ; Return

