org 100h

section .data
banner  db 13,10,'====================================',13,10
        db '   ADVANCED SECURE LOGIN SYSTEM',13,10
        db '====================================',13,10,'$'

msgU    db 13,10,'Enter Username (max 8): $'
msgP    db 13,10,'Enter Password: $'
msgOK   db 13,10,'Login Successful! Welcome, $'
msgFail db 13,10,'Incorrect Password! Please wait...$'
msgLock db 13,10,'SYSTEM LOCKED! Contact Admin.$'
msgAdm  db 13,10,'*** ADMIN MODE ACTIVATED ***$'
msgTry  db 13,10,'Attempts Left: $'
msgNew  db 13,10,'Enter New Password: $'
msgDone db 13,10,'Password Updated Successfully!$'

userpw  db '1234'
adminpw db '9999'
uname   times 9 db '$'
input   times 5 db 0
tries   db 3

section .text
start:
    ; In .COM file, CS=DS=ES=SS
    mov ax, cs
    mov ds, ax
    mov es, ax

    ; Display banner
    mov dx, banner
    mov ah, 09h
    int 21h

    ; Ask username
    mov dx, msgU
    mov ah, 09h
    int 21h

    mov di, uname
    mov cx, 8
u_read:
    mov ah, 01h
    int 21h
    cmp al, 13       ; Enter key
    je u_done
    mov [di], al
    inc di
    loop u_read
u_done:
    mov byte [di], '$'

login:
    cmp byte [tries], 0
    je near locked      ; Use near jump for longer distance

    ; Display tries left
    mov dx, msgTry
    mov ah, 09h
    int 21h
    mov al, [tries]
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h

    ; Ask password
    mov dx, msgP
    mov ah, 09h
    int 21h

    mov di, input
    mov cx, 4
p_read:
    mov ah, 08h
    int 21h
    mov [di], al
    mov dl, '*'
    mov ah, 02h
    int 21h
    inc di
    loop p_read
    mov byte [di], 0  ; Null terminate the input

    ; Check admin password
    mov si, input
    mov di, adminpw
    mov cx, 4
    cld              ; Clear direction flag (forward)
a_chk:
    cmpsb           ; Compare [si] with [di] and increment both
    jne not_admin
    loop a_chk
    ; If we get here, admin password matched
    jmp admin

not_admin:
    ; Check user password
    mov si, input
    mov di, userpw
    mov cx, 4
    cld
u_chk:
    cmpsb
    jne near wrong    ; Use near jump for longer distance
    loop u_chk

    ; User login success
    mov dx, msgOK
    mov ah, 09h
    int 21h
    mov dx, uname
    mov ah, 09h
    int 21h

    ; Change user password
    mov dx, msgNew
    mov ah, 09h
    int 21h

    mov di, userpw
    mov cx, 4
newp:
    mov ah, 08h
    int 21h
    mov [di], al
    mov dl, '*'
    mov ah, 02h
    int 21h
    inc di
    loop newp

    mov dx, msgDone
    mov ah, 09h
    int 21h
    jmp exit

wrong:
    dec byte [tries]
    mov dx, msgFail
    mov ah, 09h
    int 21h
    jmp near login    ; Use near jump for longer distance

admin:
    mov dx, msgAdm
    mov ah, 09h
    int 21h
    mov byte [tries], 3  ; Reset tries for admin

    mov dx, msgNew
    mov ah, 09h
    int 21h

    mov di, userpw
    mov cx, 4
adp:
    mov ah, 08h
    int 21h
    mov [di], al
    mov dl, '*'
    mov ah, 02h
    int 21h
    inc di
    loop adp

    mov dx, msgDone
    mov ah, 09h
    int 21h
    jmp exit

locked:
    mov dx, msgLock
    mov ah, 09h
    int 21h

exit:
    mov ah, 4Ch
    int 21h