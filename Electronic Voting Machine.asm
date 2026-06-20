.model small
.stack 100h

.data
; Messages 
welcome db "Electronic Voting Machine System",13,10,"$"
menu    db 13,10,"V = Vote | A = Admin Result : $"

nidmsg  db 13,10,"Enter NID Number: $"
fpmsg   db 13,10,"Fingerprint Verified? (Y/N): $"
yesmsg  db 13,10,"Press Y to Confirm Voting: $"

partymsg db 13,10,"Choose Party:",13,10
         db "1. Shapla",13,10
         db "2. Kolom",13,10
         db "3. Boi",13,10,"$"

success db 13,10,"Vote Successfully Cast!",13,10,"$"
smsmsg  db "Confirmation SMS Sent to Registered SIM.",13,10,"$"
invalid db 13,10,"Authentication Failed!",13,10,"$"

adminmsg db 13,10,"Enter Admin Password: $"
wrongpw  db 13,10,"Wrong Password! Access Denied.",13,10,"$"

result db 13,10,"----- FINAL RESULT -----",13,10,"$"
r1 db "Shapla Votes: $"
r2 db 13,10,"Kolom Votes: $"
r3 db 13,10,"Boi Votes: $"

w1 db 13,10,"Winner: Shapla$"
w2 db 13,10,"Winner: Kolom$"
w3 db 13,10,"Winner: Boi$"
tie db 13,10,"Result: Tie$"

exitmsg db 13,10,"System Closed.$"

;  Variables
nid  db 10,?,10 dup(?)      ; buffered input
pass db 5,?,5 dup(?)       ; admin password input
adminpass db "1234"

vote1 db 0
vote2 db 0
vote3 db 0

.code
main proc
    mov ax,@data
    mov ds,ax

;  MAIN MENU 
MAIN_MENU:
    lea dx,welcome
    mov ah,09h
    int 21h

    lea dx,menu
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h

    cmp al,'V'
    je VOTE
    cmp al,'v'
    je VOTE
    cmp al,'A'
    je ADMIN
    cmp al,'a'
    je ADMIN
    jmp MAIN_MENU

; VOTING 
VOTE:
    lea dx,nidmsg
    mov ah,09h
    int 21h
    lea dx,nid
    mov ah,0Ah
    int 21h

    lea dx,fpmsg
    mov ah,09h
    int 21h
    mov ah,01h
    int 21h
    cmp al,'Y'
    je FP_OK
    cmp al,'y'
    je FP_OK
    jmp MAIN_MENU

FP_OK:
    lea dx,yesmsg
    mov ah,09h
    int 21h
    mov ah,01h
    int 21h
    cmp al,'Y'
    je PARTY
    cmp al,'y'
    je PARTY
    jmp MAIN_MENU

PARTY:
    lea dx,partymsg
    mov ah,09h
    int 21h
    mov ah,01h
    int 21h

    cmp al,'1'
    je P1
    cmp al,'2'
    je P2
    cmp al,'3'
    je P3
    jmp MAIN_MENU

P1: inc vote1
    jmp V_DONE
P2: inc vote2
    jmp V_DONE
P3: inc vote3

V_DONE:
    lea dx,success
    mov ah,09h
    int 21h
    lea dx,smsmsg
    mov ah,09h
    int 21h
    jmp MAIN_MENU

;  ADMIN 
ADMIN:
    lea dx,adminmsg
    mov ah,09h
    int 21h
    lea dx,pass
    mov ah,0Ah
    int 21h

    mov al,pass+1        ; check length
    cmp al,4
    jne BAD_PASS

    lea si,pass+2
    lea di,adminpass
    mov cx,4

CHECK_PW:
    mov al,[si]
    cmp al,[di]
    jne BAD_PASS
    inc si
    inc di
    loop CHECK_PW

    jmp SHOW_RESULT

BAD_PASS:
    lea dx,wrongpw
    mov ah,09h
    int 21h
    jmp MAIN_MENU

; RESULT + WINNER 
SHOW_RESULT:
    lea dx,result
    mov ah,09h
    int 21h

    lea dx,r1
    mov ah,09h
    int 21h
    mov dl,vote1
    add dl,'0'
    mov ah,02h
    int 21h

    lea dx,r2
    mov ah,09h
    int 21h
    mov dl,vote2
    add dl,'0'
    mov ah,02h
    int 21h

    lea dx,r3
    mov ah,09h
    int 21h
    mov dl,vote3
    add dl,'0'
    mov ah,02h
    int 21h

; Correct Winner Logic
    mov al,vote1
    cmp al,vote2
    ja CHECK_1_3
    jb CHECK_2_3

    mov al,vote1
    cmp al,vote3
    je TIE_RESULT
    ja WIN1
    jb WIN3

CHECK_1_3:
    mov al,vote1
    cmp al,vote3
    ja WIN1
    jmp TIE_RESULT

CHECK_2_3:
    mov al,vote2
    cmp al,vote3
    ja WIN2
    jmp TIE_RESULT

WIN1:
    lea dx,w1
    mov ah,09h
    int 21h
    jmp MAIN_MENU

WIN2:
    lea dx,w2
    mov ah,09h
    int 21h
    jmp MAIN_MENU

WIN3:
    lea dx,w3
    mov ah,09h
    int 21h
    jmp MAIN_MENU

TIE_RESULT:
    lea dx,tie
    mov ah,09h
    int 21h
    jmp MAIN_MENU

main endp
end main

