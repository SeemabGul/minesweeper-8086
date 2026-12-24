; MINESWEEPER - COAL project - EMU8086 / DOS COM
; Group: Asma Zamir, Seemab Gul, Najam u Sahar
; All instructions are original 8086 instructions.
ORG 100h
JMP start

; --------------------------- DATA ---------------------------
account     db 0
frameDrawn  db 0       ; outer interface is drawn only once
emailBuf    db 41,0,41 dup(0)
nameBuf     db 21,0,21 dup(0)
loginBuf    db 21,0,21 dup(0)
savedName   db 21 dup(0)
savedEmail  db 41 dup(0)
nameLen     db 0
accountFile db 'PLAYER.DAT',0
accountData db 63 dup(0) ; length + 21-byte username + 41-byte email
fileHandle  dw 0
fileBytes   dw 0
mineCount   db 5
board       db 25 dup(0) ; 0..8 = clue, 9 = mine
state       db 25 dup(0) ; 0 hidden, 1 revealed, 2 flagged
queue       db 25 dup(0)
qHead       db 0
qTail       db 0
selRow      db 0
selCol      db 0
moves       dw 0
safeCount   db 0
flagCount   db 0
result      db 0 ; 0 playing, 1 win, 2 loss
firstMove   db 1
seed        dw 1
baseRow     db 0
baseCol     db 0
nearRow     db 0
nearCol     db 0
center      dw 0
renderIdx   dw 0
cellRow     db 0
cellCol     db 0
statusPtr   dw 0
numBuf      db 6 dup(0)
cellText    db '[ ]',0

banner      db 'M I N E S W E E P E R',0
subTitle    db 'COAL PROJECT  /  8086 ASSEMBLY EDITION',0
rule        db '======================================================================',0
credits     db 'ASMA ZAMIR  |  SEEMAB GUL  |  NAJAM U SAHAR',0
homeTitle   db 'PLAYER PORTAL',0
home1       db '[1]  Create account',0
home2       db '[2]  Login',0
home3       db '[3]  Exit',0
homeHint    db 'Select an option using the number keys.',0
signupTitle db 'CREATE YOUR ACCOUNT',0
loginTitle  db 'LOGIN TO YOUR ACCOUNT',0
emailPrompt db 'Email (max 40):',0
namePrompt  db 'Username (max 20):',0
signupHint  db 'Username: letters, digits, underscore or hyphen.',0
signupOK    db 'Account created. You can now log in.',0
emailBad    db 'Invalid email. Use a format such as player@mail.com.',0
nameBad     db 'Invalid username. Use 1-20 allowed characters.',0
loginBad    db 'Username does not match. Please try again.',0
noAccount   db 'No account exists. Create an account first.',0
existsMsg   db 'An account already exists. Please log in.',0
saveError   db 'Account could not be saved. Check folder permissions.',0
backHint    db 'Press any key to return.',0
cancelHint  db 'Leave the field empty and press Enter to cancel.',0
welcome     db 'Welcome,',0
menuTitle   db 'MAIN MENU',0
menu1       db '[1]  Start game',0
menu2       db '[2]  How to play',0
menu3       db '[3]  Select difficulty',0
menu4       db '[4]  Logout',0
menu5       db '[5]  Exit',0
modeLabel   db 'Difficulty:',0
easyMsg     db 'EASY (3 mines)',0
mediumMsg   db 'MEDIUM (5 mines)',0
hardMsg     db 'HARD (7 mines)',0
diffTitle   db 'SELECT DIFFICULTY',0
diff1       db '[1] Easy      3 mines / 22 safe cells',0
diff2       db '[2] Medium    5 mines / 20 safe cells',0
diff3       db '[3] Hard      7 mines / 18 safe cells',0
diff4       db '[Esc] Back',0
helpTitle   db 'HOW TO PLAY',0
help1       db 'Reveal all safe cells without hitting a mine.',0
help2       db 'Numbers tell you how many mines touch a cell (8 neighbors).',0
help3       db 'Arrow keys or W/A/S/D  : move the highlighted selector',0
help4       db 'Enter or Space         : reveal the selected cell',0
help5       db 'F                      : place or remove a flag',0
help6       db 'R                      : start a fresh round',0
help7       db 'Esc                    : return to the main menu',0
help8       db 'Blank revealed cells open nearby safe cells automatically.',0
help9       db 'First reveal is always safe. Each safe cell earns 10 points.',0
help10      db 'Moves count successful reveals and flag changes only.',0
playerLabel db 'PLAYER:',0
mineLabel   db 'MINES:',0
flagLabel   db 'FLAGS:',0
moveLabel   db 'MOVES:',0
scoreLabel  db 'SCORE:',0
safeLabel   db 'SAFE LEFT:',0
blankTwo    db '  ',0
colLabels   db '1    2    3    4    5',0
legend1     db '[#] Hidden   [F] Flag   [*] Mine   [ ] Empty',0
legend2     db 'Arrows/WASD: move   Enter/Space: reveal   F: flag',0
legend3     db 'R: restart    Esc: menu',0
readyMsg    db 'Find the safe cells. Your first reveal is protected.',0
flagMsg     db 'Flag updated.',0
flagLimit   db 'All available flags are in use.',0
blockedMsg  db 'Remove the flag before revealing this cell.',0
openMsg     db 'This cell is already revealed.',0
revealedMsg db 'Safe cell revealed.',0
winMsg      db 'VICTORY! You cleared every safe cell.',0
loseMsg     db 'GAME OVER! You hit a mine.',0
endHint     db 'R: play again   Enter/Esc: main menu',0
quitMsg     db 'Thank you for playing Minesweeper!',0
rowText     db '1',0

; ------------------------ ENTRY / PORTAL ---------------------
start:
    push cs
    pop ds
    cld
    mov ax,0003h
    int 10h
    ; Seed once with BIOS clock; subsequent rounds advance the seed.
    mov ah,00h
    int 1Ah
    xor dx,cx
    or dx,1
    mov seed,dx
    call load_account

portal:
    call frame
    mov dh,7
    mov dl,33
    mov bl,0Bh
    lea si,homeTitle
    call text_at
    mov dh,10
    mov dl,29
    mov bl,1Fh
    lea si,home1
    call text_at
    mov dh,12
    lea si,home2
    call text_at
    mov dh,14
    lea si,home3
    call text_at
    mov dh,19
    mov dl,20
    mov bl,0Eh
    lea si,homeHint
    call text_at
portal_key:
    call get_key
    cmp al,'1'
    jne portal_not1
    jmp signup
portal_not1:
    cmp al,'2'
    jne portal_not2
    jmp login
portal_not2:
    cmp al,'3'
    jne portal_key
    jmp quit_program

signup:
    call frame
    mov dh,7
    mov dl,29
    mov bl,0Bh
    lea si,signupTitle
    call text_at
    ; Always allow signup. save_account replaces the existing PLAYER.DAT.
signup_fields:
    mov dh,10
    mov dl,12
    mov bl,0Fh
    lea si,emailPrompt
    call text_at
    mov dh,11
    mov dl,12
    call cursor_at
    lea dx,emailBuf
    call read_line
    cmp byte ptr [emailBuf+1],0
    jne signup_check_email
    jmp portal
signup_check_email:
    call valid_email
    cmp al,1
    je signup_name
    lea si,emailBad
    call notice
    jmp signup
signup_name:
    mov dh,13
    mov dl,12
    mov bl,0Fh
    lea si,namePrompt
    call text_at
    mov dh,16
    mov dl,12
    mov bl,07h
    lea si,signupHint
    call text_at
    mov dh,17
    lea si,cancelHint
    call text_at
    mov dh,14
    mov dl,12
    call cursor_at
    lea dx,nameBuf
    call read_line
    cmp byte ptr [nameBuf+1],0
    jne signup_check_name
    jmp portal
signup_check_name:
    call valid_name
    cmp al,1
    je signup_save
    lea si,nameBad
    call notice
    jmp signup
signup_save:
    ; Store both strings, including a zero terminator for display.
    xor cx,cx
    mov cl,[emailBuf+1]
    lea si,emailBuf+2
    lea di,savedEmail
    call copy_string
    xor cx,cx
    mov cl,[nameBuf+1]
    mov nameLen,cl
    lea si,nameBuf+2
    lea di,savedName
    call copy_string
    call save_account
    cmp account,1
    je signup_saved_ok
    lea si,saveError
    call notice
    jmp portal
signup_saved_ok:
    lea si,signupOK
    call notice
    jmp portal

login:
    call frame
    mov dh,7
    mov dl,30
    mov bl,0Bh
    lea si,loginTitle
    call text_at
    cmp account,1
    je login_fields
    lea si,noAccount
    call notice
    jmp portal
login_fields:
    mov dh,10
    mov dl,12
    mov bl,0Fh
    lea si,namePrompt
    call text_at
    mov dh,16
    mov bl,07h
    lea si,cancelHint
    call text_at
    mov dh,11
    mov dl,12
    call cursor_at
    lea dx,loginBuf
    call read_line
    mov al,[loginBuf+1]
    or al,al
    jnz login_compare
    jmp portal
login_compare:
    cmp al,nameLen
    jne login_fail
    xor cx,cx
    mov cl,nameLen
    lea si,loginBuf+2
    lea di,savedName
login_loop:
    mov al,[si]
    cmp al,[di]
    jne login_fail
    inc si
    inc di
    loop login_loop
    jmp main_menu
login_fail:
    lea si,loginBad
    call notice
    jmp login

; -------------------------- MAIN MENU -----------------------
main_menu:
    call frame
    mov dh,7
    mov dl,28
    mov bl,0Ah
    lea si,welcome
    call text_at
    mov dl,37
    lea si,savedName
    call text_at
    mov dh,9
    mov dl,35
    mov bl,0Bh
    lea si,menuTitle
    call text_at
    mov dh,11
    mov dl,28
    mov bl,1Fh
    lea si,menu1
    call text_at
    inc dh
    lea si,menu2
    call text_at
    inc dh
    lea si,menu3
    call text_at
    inc dh
    lea si,menu4
    call text_at
    inc dh
    lea si,menu5
    call text_at
    mov dh,18
    mov dl,21
    mov bl,0Eh
    lea si,modeLabel
    call text_at
    mov dl,33
    call mode_text
    call text_at
menu_key:
    call get_key
    cmp al,'1'
    jne menu_not1
    jmp new_game
menu_not1:
    cmp al,'2'
    jne menu_not2
    jmp instructions
menu_not2:
    cmp al,'3'
    jne menu_not3
    jmp difficulty
menu_not3:
    cmp al,'4'
    jne menu_not4
    jmp portal
menu_not4:
    cmp al,'5'
    jne menu_key
    jmp quit_program

difficulty:
    call frame
    mov dh,7
    mov dl,30
    mov bl,0Bh
    lea si,diffTitle
    call text_at
    mov dh,10
    mov dl,22
    mov bl,1Fh
    lea si,diff1
    call text_at
    add dh,2
    lea si,diff2
    call text_at
    add dh,2
    lea si,diff3
    call text_at
    add dh,3
    mov bl,07h
    lea si,diff4
    call text_at
diff_key:
    call get_key
    cmp al,27
    jne diff_notesc
    jmp main_menu
diff_notesc:
    cmp al,'1'
    jne diff_not1
    mov mineCount,3
    jmp main_menu
diff_not1:
    cmp al,'2'
    jne diff_not2
    mov mineCount,5
    jmp main_menu
diff_not2:
    cmp al,'3'
    jne diff_key
    mov mineCount,7
    jmp main_menu

instructions:
    call frame
    mov dh,6
    mov dl,34
    mov bl,0Bh
    lea si,helpTitle
    call text_at
    mov dh,8
    mov dl,8
    mov bl,0Fh
    lea si,help1
    call text_at
    inc dh
    lea si,help2
    call text_at
    inc dh
    lea si,help3
    call text_at
    inc dh
    lea si,help4
    call text_at
    inc dh
    lea si,help5
    call text_at
    inc dh
    lea si,help6
    call text_at
    inc dh
    lea si,help7
    call text_at
    inc dh
    lea si,help8
    call text_at
    inc dh
    lea si,help9
    call text_at
    inc dh
    lea si,help10
    call text_at
    mov dh,20
    mov dl,25
    mov bl,0Eh
    lea si,backHint
    call text_at
    call get_key
    jmp main_menu

; ================= MEMBER 1: BOARD & MINE GENERATION ================
new_game:
    ; Clear the play area once when entering a new round.
    ; draw_game updates the existing screen without clearing it on every key.
    call frame
    call init_board
    jmp game_loop

init_board proc
    xor bx,bx
init_loop:
    mov byte ptr [board+bx],0
    mov byte ptr [state+bx],0
    inc bx
    cmp bx,25
    jb init_loop
    mov selRow,0
    mov selCol,0
    mov moves,0
    mov safeCount,0
    mov flagCount,0
    mov result,0
    mov firstMove,1
    lea ax,readyMsg
    mov statusPtr,ax
    ret
init_board endp

; AX returns random index 0..24. 16-bit LCG, full period 65536.
random_cell proc
    push bx
    push dx
    mov ax,seed
    mov bx,25173
    mul bx
    add ax,13849
    mov seed,ax
    xor dx,dx
    mov bx,25
    div bx
    mov ax,dx
    pop dx
    pop bx
    ret
random_cell endp

; Generate on the first reveal, protecting the selected cell.
generate_board proc
    call selected_index
    mov di,bx
    xor cx,cx
    mov cl,mineCount
place_mines:
    call random_cell
    mov bx,ax
    cmp bx,di
    je place_mines
    cmp byte ptr [board+bx],9
    je place_mines
    mov byte ptr [board+bx],9
    loop place_mines
    ; Compute the clue of every non-mine cell.
    xor si,si
clue_loop:
    cmp byte ptr [board+si],9
    je clue_next
    mov bx,si
    call begin_neighbors
    xor cx,cx
clue_neighbor:
    call next_neighbor
    jc clue_done
    cmp byte ptr [board+bx],9
    jne clue_neighbor
    inc cl
    jmp clue_neighbor
clue_done:
    mov [board+si],cl
clue_next:
    inc si
    cmp si,25
    jb clue_loop
    ret
generate_board endp

; Neighbor iterator: BX=center index. Rows/columns are signed
; conceptually; FFh represents -1 and is skipped by unsigned bounds.
; next_neighbor returns BX=index, CF=0; CF=1 when exhausted.
begin_neighbors proc
    push ax
    push dx
    mov center,bx
    mov ax,bx
    mov dl,5
    div dl
    mov baseRow,al
    mov baseCol,ah
    dec al
    dec ah
    mov nearRow,al
    mov nearCol,ah
    pop dx
    pop ax
    ret
begin_neighbors endp

next_neighbor proc
    push ax
    push dx
neighbor_scan:
    mov al,baseRow
    add al,2
    cmp nearRow,al
    je neighbor_end
    mov al,nearRow
    mov dl,nearCol
    ; Advance the cursor before returning the candidate.
    inc nearCol
    mov ah,baseCol
    add ah,2
    cmp nearCol,ah
    jne neighbor_check
    mov ah,baseCol
    dec ah
    mov nearCol,ah
    inc nearRow
neighbor_check:
    cmp al,5
    jae neighbor_scan
    cmp dl,5
    jae neighbor_scan
    mov ah,0
    mov bl,5
    mul bl
    xor dh,dh
    add ax,dx
    mov bx,ax
    cmp bx,center
    je neighbor_scan
    pop dx
    pop ax
    clc
    ret
neighbor_end:
    pop dx
    pop ax
    stc
    ret
next_neighbor endp

; Draw dashboard and board. Selected cell gets inverse colors.
draw_game proc
    ; Do not clear the whole middle area here: this routine runs after
    ; every key press. Update the existing board in place for faster play.
    mov dh,6
    mov dl,6
    mov bl,0Bh
    lea si,playerLabel
    call text_at
    mov dl,14
    mov bl,0Fh
    lea si,savedName
    call text_at
    mov dl,52
    mov bl,0Eh
    call mode_text
    call text_at
    mov dh,8
    mov dl,6
    mov bl,07h
    lea si,mineLabel
    call text_at
    mov dl,13
    xor ax,ax
    mov al,mineCount
    call number_at
    mov dl,20
    lea si,flagLabel
    call text_at
    mov dl,27
    xor ax,ax
    mov al,flagCount
    call number_at
    mov dl,34
    lea si,moveLabel
    call text_at
    mov dl,41
    mov ax,moves
    call number_at
    mov dl,50
    lea si,scoreLabel
    call text_at
    mov dl,57
    xor ax,ax
    mov al,safeCount
    mov cl,10
    mul cl
    call number_at
    mov dh,10
    mov dl,28
    mov bl,0Bh
    lea si,colLabels
    call text_at
    mov renderIdx,0
    mov cellRow,0
render_rows:
    mov al,cellRow
    add al,'1'
    mov rowText,al
    mov dh,cellRow
    add dh,11
    mov dl,24
    mov bl,0Bh
    lea si,rowText
    call text_at
    mov cellCol,0
render_cols:
    mov bx,renderIdx
    mov al,'#'
    mov dl,1Fh
    cmp result,2
    jne render_state
    cmp byte ptr [board+bx],9
    jne render_state
    mov al,'*'
    mov dl,4Fh
    jmp render_symbol
render_state:
    cmp byte ptr [state+bx],2
    jne render_notflag
    mov al,'F'
    mov dl,6Eh
    jmp render_symbol
render_notflag:
    cmp byte ptr [state+bx],1
    jne render_symbol
    mov al,[board+bx]
    or al,al
    jnz render_number
    mov al,' '
    mov dl,70h
    jmp render_symbol
render_number:
    add al,'0'
    mov dl,71h
    cmp al,'2'
    jne render_not2
    mov dl,72h
render_not2:
    cmp al,'3'
    jb render_symbol
    mov dl,74h
render_symbol:
    mov [cellText+1],al
    mov bl,dl
    mov al,cellRow
    cmp al,selRow
    jne render_position
    mov al,cellCol
    cmp al,selCol
    jne render_position
    cmp result,0
    jne render_position
    mov bl,3Eh
render_position:
    mov dh,cellRow
    add dh,11
    mov al,cellCol
    mov dl,5
    mul dl
    add al,27
    mov dl,al
    lea si,cellText
    call text_at
    inc renderIdx
    inc cellCol
    cmp cellCol,5
    jb render_cols_jump
    jmp render_row_next
render_cols_jump:
    jmp render_cols
render_row_next:
    inc cellRow
    cmp cellRow,5
    jae render_finish
    jmp render_rows
render_finish:
    mov dh,11
    mov dl,56
    mov bl,07h
    lea si,safeLabel
    call text_at
    mov dh,12
    lea si,blankTwo      ; erase old digits (20 -> 9 must not show 90)
    call text_at
    xor ax,ax
    mov al,25
    sub al,mineCount
    sub al,safeCount
    call number_at
    mov dh,17
    mov dl,17
    mov bl,07h
    lea si,legend1
    call text_at
    mov dh,18
    mov dl,15
    lea si,legend2
    call text_at
    mov dh,19
    mov dl,27
    lea si,legend3
    call text_at
    ; Clear only the status text row so a shorter message cannot leave
    ; characters from the previous message on screen.
    push ax
    push cx
    push di
    push es
    mov ax,0B800h
    mov es,ax
    mov ax,0720h
    mov di,0D30h
    mov cx,68
    rep stosw
    pop es
    pop di
    pop cx
    pop ax
    mov dh,21
    mov dl,8
    mov bl,0Eh
    cmp result,1
    jne render_notwin
    mov bl,0Ah
render_notwin:
    cmp result,2
    jne render_status
    mov bl,0Ch
render_status:
    mov si,statusPtr
    call text_at
    cmp result,0
    je render_return
    mov dh,22
    mov dl,21
    mov bl,0Fh
    lea si,endHint
    call text_at
render_return:
    ret
draw_game endp

; ================= MEMBER 2: PLAYER CONTROLS & GAME LOGIC ============
game_loop:
    call draw_game
    call get_key
    cmp result,0
    je active_keys
    jmp result_keys
active_keys:
    cmp al,27
    jne key_notesc
    jmp main_menu
key_notesc:
    cmp al,'r'
    jne key_notrestart
    jmp new_game
key_notrestart:
    cmp al,'f'
    jne key_notflag
    call toggle_flag
    jmp game_loop
key_notflag:
    cmp al,13
    je key_reveal
    cmp al,' '
    jne key_movement
key_reveal:
    call reveal_cell
    call check_win
    jmp game_loop
key_movement:
    cmp al,'w'
    je move_up
    cmp al,'s'
    je move_down
    cmp al,'a'
    je move_left
    cmp al,'d'
    je move_right
    cmp al,0
    je scan_movement
    cmp al,0E0h
    jne no_move
scan_movement:
    cmp ah,48h
    je move_up
    cmp ah,50h
    je move_down
    cmp ah,4Bh
    je move_left
    cmp ah,4Dh
    je move_right
no_move:
    ; Ignore unknown keys, without incrementing the move counter.
    jmp game_loop
move_up:
    cmp selRow,0
    je no_move
    dec selRow
    jmp game_loop
move_down:
    cmp selRow,4
    je no_move
    inc selRow
    jmp game_loop
move_left:
    cmp selCol,0
    je no_move
    dec selCol
    jmp game_loop
move_right:
    cmp selCol,4
    je no_move
    inc selCol
    jmp game_loop

; Map selected row/column to BX = row*5+column.
selected_index proc
    push ax
    mov al,selRow
    mov bl,5
    mul bl
    xor bx,bx
    mov bl,selCol
    add bx,ax
    pop ax
    ret
selected_index endp

toggle_flag proc
    call selected_index
    cmp byte ptr [state+bx],1
    je flag_already_open
    cmp byte ptr [state+bx],2
    je remove_flag
    mov al,flagCount
    cmp al,mineCount
    jae flag_full
    mov byte ptr [state+bx],2
    inc flagCount
    jmp flag_changed
remove_flag:
    mov byte ptr [state+bx],0
    dec flagCount
flag_changed:
    call count_move
    lea ax,flagMsg
    mov statusPtr,ax
    ret
flag_full:
    lea ax,flagLimit
    mov statusPtr,ax
    ret
flag_already_open:
    lea ax,openMsg
    mov statusPtr,ax
    ret
toggle_flag endp

reveal_cell proc
    call selected_index
    cmp byte ptr [state+bx],2
    jne reveal_notflag
    lea ax,blockedMsg
    mov statusPtr,ax
    ret
reveal_notflag:
    cmp byte ptr [state+bx],1
    jne reveal_new
    lea ax,openMsg
    mov statusPtr,ax
    ret
reveal_new:
    call count_move
    cmp firstMove,1
    jne reveal_generated
    call generate_board
    mov firstMove,0
    call selected_index
reveal_generated:
    cmp byte ptr [board+bx],9
    jne reveal_safe
    mov result,2
    lea ax,loseMsg
    mov statusPtr,ax
    ret
reveal_safe:
    call flood_reveal
    lea ax,revealedMsg
    mov statusPtr,ax
    ret
reveal_cell endp

; Breadth-first flood fill. A cell is marked before enqueueing,
; so no cell can be enqueued twice. Capacity = 25 cells.
flood_reveal proc
    mov qHead,0
    mov qTail,0
    call open_safe_cell
flood_loop:
    mov al,qHead
    cmp al,qTail
    jae flood_done
    xor bx,bx
    mov bl,al
    mov al,[queue+bx]
    inc qHead
    xor bx,bx
    mov bl,al
    call begin_neighbors
flood_neighbor:
    call next_neighbor
    jc flood_loop
    cmp byte ptr [state+bx],0
    jne flood_neighbor
    cmp byte ptr [board+bx],9
    je flood_neighbor
    call open_safe_cell
    jmp flood_neighbor
flood_done:
    ret
flood_reveal endp

; BX is a hidden safe cell. Reveal it; enqueue only zero clues.
open_safe_cell proc
    mov byte ptr [state+bx],1
    inc safeCount
    cmp byte ptr [board+bx],0
    jne open_safe_done
    push si
    xor ax,ax
    mov al,qTail
    mov si,ax
    mov [queue+si],bl
    inc qTail
    pop si
open_safe_done:
    ret
open_safe_cell endp

; ================= MEMBER 3: GAME STATUS & RESULTS ==================
count_move proc
    ; Saturate instead of wrapping if a player makes 65535 moves.
    cmp moves,0FFFFh
    je count_done
    inc moves
count_done:
    ret
count_move endp

check_win proc
    cmp result,0
    jne win_check_done
    mov al,25
    sub al,mineCount
    cmp al,safeCount
    jne win_check_done
    mov result,1
    lea ax,winMsg
    mov statusPtr,ax
win_check_done:
    ret
check_win endp

result_keys:
    cmp al,'r'
    jne result_notrestart
    jmp new_game
result_notrestart:
    cmp al,13
    jne result_notenter
    jmp main_menu
result_notenter:
    cmp al,27
    jne result_other
    jmp main_menu
result_other:
    jmp game_loop

 ; ===================== PERMANENT ACCOUNT FILE =====================
; PLAYER.DAT format: 1 byte username length, 21 username bytes,
; and 41 email bytes. Keep PLAYER.DAT beside the program.

save_account proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov byte ptr [accountData],0
    mov al,nameLen
    mov [accountData],al

    lea si,savedName
    lea di,accountData+1
    mov cx,21
save_name_copy:
    mov al,[si]
    mov [di],al
    inc si
    inc di
    loop save_name_copy

    lea si,savedEmail
    lea di,accountData+22
    mov cx,41
save_email_copy:
    mov al,[si]
    mov [di],al
    inc si
    inc di
    loop save_email_copy

    mov ah,3Ch
    xor cx,cx
    lea dx,accountFile
    int 21h
    jc save_failed
    mov fileHandle,ax

    mov ah,40h
    mov bx,fileHandle
    mov cx,63
    lea dx,accountData
    int 21h
    jc save_close_failed
    cmp ax,63
    jne save_close_failed

    mov ah,3Eh
    mov bx,fileHandle
    int 21h
    jc save_failed
    mov account,1
    jmp save_done

save_close_failed:
    mov ah,3Eh
    mov bx,fileHandle
    int 21h
save_failed:
    mov account,0
save_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
save_account endp

load_account proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov account,0
    mov ah,3Dh
    mov al,0
    lea dx,accountFile
    int 21h
    jc load_done
    mov fileHandle,ax

    mov ah,3Fh
    mov bx,fileHandle
    mov cx,63
    lea dx,accountData
    int 21h
    mov fileBytes,ax

    mov ah,3Eh
    mov bx,fileHandle
    int 21h

    cmp fileBytes,63
    jne load_done
    mov al,[accountData]
    cmp al,1
    jb load_done
    cmp al,20
    ja load_done
    mov nameLen,al

    lea si,accountData+1
    lea di,savedName
    mov cx,21
load_name_copy:
    mov al,[si]
    mov [di],al
    inc si
    inc di
    loop load_name_copy

    lea si,accountData+22
    lea di,savedEmail
    mov cx,41
load_email_copy:
    mov al,[si]
    mov [di],al
    inc si
    inc di
    loop load_email_copy

    mov account,1
load_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
load_account endp

; ======================= SHARED PROCEDURES ==========================
; Basic structural email validation, not Internet verification.
valid_email proc
    xor cx,cx
    mov cl,[emailBuf+1]
    cmp cx,5
    jb email_invalid
    lea si,emailBuf+2
    xor bx,bx ; BL=seen @; BH=seen domain dot
    xor dx,dx ; DL=characters since @ or last domain dot
email_scan:
    mov al,[si]
    cmp al,33
    jb email_invalid
    cmp al,126
    ja email_invalid
    cmp al,'@'
    jne email_not_at
    cmp bl,0
    jne email_invalid
    cmp dl,0
    je email_invalid
    mov bl,1
    mov dl,0
    jmp email_next
email_not_at:
    cmp al,'.'
    jne email_normal
    cmp bl,1
    jne email_normal
    cmp dl,0
    je email_invalid
    mov bh,1
    mov dl,0
    jmp email_next
email_normal:
    inc dl
email_next:
    inc si
    loop email_scan
    cmp bx,0101h
    jne email_invalid
    cmp dl,0
    je email_invalid
    mov al,1
    ret
email_invalid:
    xor al,al
    ret
valid_email endp

valid_name proc
    xor cx,cx
    mov cl,[nameBuf+1]
    jcxz name_invalid
    lea si,nameBuf+2
name_scan:
    mov al,[si]
    cmp al,' '
    je name_next
    cmp al,'_'
    je name_next
    cmp al,'-'
    je name_next
    cmp al,'0'
    jb name_invalid
    cmp al,'9'
    jbe name_next
    cmp al,'A'
    jb name_invalid
    cmp al,'Z'
    jbe name_next
    cmp al,'a'
    jb name_invalid
    cmp al,'z'
    ja name_invalid
name_next:
    inc si
    loop name_scan
    mov al,1
    ret
name_invalid:
    xor al,al
    ret
valid_name endp

copy_string proc
    ; DS:SI source, DS:DI destination, CX length.
    jcxz copy_done
copy_loop:
    mov al,[si]
    mov [di],al
    inc si
    inc di
    loop copy_loop
copy_done:
    mov byte ptr [di],0
    ret
copy_string endp

read_line proc
    ; DOS buffered keyboard entry, including Backspace and Enter.
    push bx
    mov bx,dx
    mov byte ptr [bx+1],0
    mov ah,0Ah
    int 21h
    pop bx
    ret
read_line endp

get_key proc
    ; BIOS keyboard: AL ASCII, AH scan code. Normalize A-Z only.
    mov ah,0
    int 16h
    cmp al,'A'
    jb key_done
    cmp al,'Z'
    ja key_done
    add al,32
key_done:
    ret
get_key endp

mode_text proc
    lea si,easyMsg
    cmp mineCount,3
    je mode_done
    lea si,mediumMsg
    cmp mineCount,5
    je mode_done
    lea si,hardMsg
mode_done:
    ret
mode_text endp

notice proc
    ; DS:SI points to status text.
    mov dh,19
    mov dl,9
    mov bl,0Eh
    call text_at
    mov dh,21
    mov dl,25
    mov bl,07h
    lea si,backHint
    call text_at
    call get_key
    ret
notice endp

; Render 80x25 color text using BIOS scroll and B800h video RAM.
frame proc
    push ax
    push bx
    push cx
    push dx
    push si
    cmp frameDrawn,1
    je frame_clear_middle

    ; First display: clear the complete screen and draw the fixed frame.
    mov ax,0600h
    mov bh,07h
    xor cx,cx
    mov dx,184Fh
    int 10h
    jmp frame_draw_fixed

frame_clear_middle:
    ; Later screens: clear only the content area, preserving header,
    ; top rule, bottom rule and group credits.
    mov ax,0600h
    mov bh,07h
    mov cx,0500h
    mov dx,164Fh
    int 10h
    jmp frame_done

frame_draw_fixed:
    mov frameDrawn,1
    mov dh,0
    mov dl,0
    call cursor_at
    mov dh,1
    mov dl,30
    mov bl,0Bh
    lea si,banner
    call text_at
    mov dh,2
    mov dl,22
    mov bl,07h
    lea si,subTitle
    call text_at
    mov dh,4
    mov dl,5
    mov bl,0Bh
    lea si,rule
    call text_at
    mov dh,23
    call text_at
    mov dh,24
    mov dl,18
    mov bl,08h
    lea si,credits
    call text_at
    ; Park cursor outside active content.
    mov dh,24
    mov dl,79
    call cursor_at

frame_done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
frame endp

cursor_at proc
    push ax
    push bx
    push dx
    mov ah,02h
    mov bh,0
    int 10h
    pop dx
    pop bx
    pop ax
    ret
cursor_at endp

; DH=row, DL=column, BL=color attribute, DS:SI=zero-ended text.
; All registers and ES preserved; no cursor movement.
text_at proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    mov ax,0B800h
    mov es,ax
    xor ax,ax
    mov al,dh
    mov cl,80
    mul cl
    xor dh,dh
    add ax,dx
    shl ax,1
    mov di,ax
    mov ah,bl
text_loop:
    lodsb
    or al,al
    jz text_done
    stosw
    jmp text_loop
text_done:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
text_at endp

; AX=unsigned number, DH/DL position, BL color. Print decimal.
number_at proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push dx
    lea di,numBuf+5
    mov byte ptr [di],0
    mov cx,10
number_loop:
    xor dx,dx
    div cx
    add dl,'0'
    dec di
    mov [di],dl
    or ax,ax
    jnz number_loop
    mov si,di
    pop dx
    call text_at
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
number_at endp

quit_program:
    call frame
    mov dh,11
    mov dl,23
    mov bl,0Ah
    lea si,quitMsg
    call text_at
    mov dh,14
    mov dl,25
    mov bl,07h
    lea si,backHint
    call text_at
    call get_key
    mov ax,0003h
    int 10h
    mov ax,4C00h
    int 21h
END
