; ChangeState(newstate) - set the state, restart its timer, drop stale keys
ChangeState:
        push bp
        mov  bp,sp
        push ax
        mov  ax,[bp+4]
        mov  [state],ax
        mov  word [state_timer],0
        call ClearEdges
        pop  ax
        pop  bp
        ret  2

StateNone:
        ret

; DrawGame - frame step 9: clear, then tiles, items, enemies, Mario, HUD
DrawGame:
        push C_SKY
        call ClearFrame
        push 0
        push 192
        push SCREEN_W
        push 8
        push C_BLACK
        call FillRect                   ; bottom 8 pixels stay black
        call DrawMap
        call DrawCoinPop
        call DrawMushrooms
        call DrawEnemies
        call DrawMario
        call DrawHUD
        ret

; CheckEnd - frame step 7: pit, clock at 0, flag pole
CheckEnd:
        push ax
        cmp  word [state],ST_PLAYING
        jne  .out
        mov  ax,[mario_y]
        sub  ax,[mario_h]               ; top of Mario
        cmp  ax,PIT_Y
        jl   .nopit
        push 1                          ; pit: no hop
        call StartDeath
        jmp  .out

.nopit: cmp  word [time_left],0
        jne  .noclock
        push 0
        call StartDeath
        jmp  .out
.noclock:
        call CheckFlag
        test ax,ax
        jz   .out
        call StartWin
.out:   pop  ax
        ret

; StateTitle - Up/Down move the highlight, Enter selects, Esc exits
StateTitle:
        push ax
        push SC_UP
        call KeyPressed
        test ax,ax
        jz   .noup
        mov  word [title_sel],0

.noup:  push SC_DOWN
        call KeyPressed
        test ax,ax
        jz   .nodown
        mov  word [title_sel],1
.nodown:
        push SC_F3
        call KeyPressed
        test ax,ax
        jz   .nof3
        xor  byte [title_test],1        ; debug: colour test strip

.nof3:  push SC_ESC
        call KeyPressed
        test ax,ax
        jz   .noesc
        push ST_EXIT
        call ChangeState
        jmp  .out

.noesc: push SC_ENTER
        call KeyPressed
        test ax,ax
        jz   .draw
        cmp  word [title_sel],0
        jne  .doexit
        call NewGame                    ; START: fresh game
        push ST_PLAYING
        call ChangeState
        jmp  .out

.doexit:
        push ST_EXIT
        call ChangeState
        jmp  .out

.draw:  push word [title_sel]
        call DrawTitleScreen
        call PresentFrame

.out:   pop  ax
        ret

; StatePlaying - the frame order of the manual (steps 2-10; step 1 = the wait
; in the main loop)
StatePlaying:
        push ax
        push SC_P
        call KeyPressed
        test ax,ax
        jz   .nop
        push ST_PAUSED
        call ChangeState
        jmp  .out

.nop:   push SC_ESC
        call KeyPressed
        test ax,ax
        jz   .noesc
        push ST_TITLE
        call ChangeState
        jmp  .out

.noesc: push SC_F1                      ; debug key: time left = 5 s
        call KeyPressed
        test ax,ax
        jz   .nof1
        mov  word [time_left],5

.nof1:  push SC_F2                      ; debug key: 99 coins
        call KeyPressed
        test ax,ax
        jz   .nof2
        mov  word [coins],99

.nof2:  call UpdateMario                ; 2-3 keys, physics, tile collision
        call UpdateEnemies              ; 4
        call UpdateMushrooms            ; 4 (+ collecting, 5)
        call UpdateCoinPop
        call ResolveEnemies             ; 5 stomp / hurt / kick
        call CollectCoins               ; 5
        call ClockTick                  ; 6
        cmp  word [invuln_timer],0
        je   .noinv
        dec  word [invuln_timer]

.noinv: call CheckEnd                   ; 7
        cmp  word [state],ST_PLAYING
        jne  .out                       ; changed state: nothing more this frame
        call UpdateCamera               ; 8
        call DrawGame                   ; 9
        call PresentFrame               ; 10

.out:   pop  ax
        ret

; StatePaused - picture stays, "PAUSED" on top, everything frozen
StatePaused:
        push ax
        push SC_P
        call KeyPressed
        test ax,ax
        jz   .nop
        push ST_PLAYING
        call ChangeState
        jmp  .out

.nop:   push SC_ESC
        call KeyPressed
        test ax,ax
        jz   .draw
        push ST_TITLE
        call ChangeState
        jmp  .out

.draw:  call DrawPausedOverlay          ; drawn over the kept frame buffer
        call PresentFrame

.out:   pop  ax
        ret

; StateDying - hop (not for pits), then fall with gravity and no collisions
StateDying:
        push ax
        mov  ax,[mario_vy]
        add  ax,GRAVITY
        cmp  ax,MAX_FALL
        jle  .ok
        mov  ax,MAX_FALL

.ok:    mov  [mario_vy],ax
        push mario_yf
        push ax
        call AddFixed
        inc  word [state_timer]
        call DrawGame
        call PresentFrame
        cmp  word [state_timer],DEATH_FRAMES
        jb   .out
        dec  word [lives]               ; lives - 1
        jnz  .life
        push ST_GAMEOVER
        call ChangeState
        jmp  .out

.life:  push ST_LIFELOST
        call ChangeState

.out:   pop  ax
        ret

; StateLifeLost - about 2 s, then the level restarts
StateLifeLost:
        inc  word [state_timer]
        call DrawLifeLost
        call PresentFrame
        cmp  word [state_timer],LIFE_FRAMES
        jb   .out
        call ResetLevel
        push ST_PLAYING
        call ChangeState
.out:   ret

; StateWin - slide down the pole (about 1 s), walk to the castle (about 1 s)
StateWin:
        push ax
        inc  word [state_timer]
        mov  ax,[state_timer]
        cmp  ax,SLIDE_FRAMES
        ja   .walk
        cmp  word [mario_y],BASE_Y
        jge  .draw
        add  word [mario_y],4
        cmp  word [mario_y],BASE_Y
        jle  .draw
        mov  word [mario_y],BASE_Y
        jmp  .draw

.walk:  cmp  ax,SLIDE_FRAMES+1
        jne  .step
        mov  word [mario_y],MARIO_START_Y   ; step off the base block
        mov  byte [on_ground],1
        mov  word [mario_vx],MAX_WALK       ; (only used for the walking pose)

.step:  add  word [mario_x],2

.draw:  call DrawGame
        call PresentFrame
        cmp  word [state_timer],SLIDE_FRAMES+WALK_FRAMES
        jb   .out
        push ST_COMPLETE
        call ChangeState

.out:   pop  ax
        ret

; StateComplete - adds time_left*50 once, shows the tally, Enter -> title
StateComplete:
        push ax
        push dx
        cmp  word [state_timer],0
        jne  .show
        mov  ax,[score]
        mov  [score_before],ax
        mov  ax,[score+2]
        mov  [score_before+2],ax
        mov  ax,[time_left]
        mov  dx,50
        mul  dx                         ; bonus = time left * 50
        mov  [bonus_val],ax
        push ax
        call AddScore

.show:  inc  word [state_timer]
        call DrawComplete
        call PresentFrame
        push SC_ENTER
        call KeyPressed
        test ax,ax
        jz   .out
        push ST_TITLE
        call ChangeState

.out:   pop  dx
        pop  ax
        ret

; StateGameOver - final score, Enter -> title
StateGameOver:
        push ax
        call DrawGameOver
        call PresentFrame
        push SC_ENTER
        call KeyPressed
        test ax,ax
        jz   .out
        push ST_TITLE
        call ChangeState
.out:   pop  ax
        ret

state           dw ST_TITLE
state_timer     dw 0
title_sel       dw 0
state_table     dw StateTitle, StatePlaying, StatePaused, StateDying
                dw StateLifeLost, StateWin, StateComplete, StateGameOver
                dw StateNone
