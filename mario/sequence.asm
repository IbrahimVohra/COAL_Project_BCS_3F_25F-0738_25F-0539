; ResetLevel - map, enemies, mushrooms, clock, camera and Mario back to start
; Score, coins and lives are kept.  Mario always restarts Small (HP 1).
ResetLevel:
        push ax
        call ResetMap                   ; REP MOVSB from the original copy
        call ResetEnemies
        mov  word [mario_xf],0
        mov  word [mario_x],MARIO_START_X
        mov  word [mario_yf],0
        mov  word [mario_y],MARIO_START_Y
        mov  word [mario_prev_y],MARIO_START_Y
        mov  word [mario_vx],0
        mov  word [mario_vy],0
        push 1
        call SetHP
        mov  word [invuln_timer],0
        mov  word [stomp_chain],0
        mov  byte [on_ground],1
        mov  byte [jump_lock],1         ; no jump until Space is released
        mov  byte [facing],1
        mov  word [camera_x],0
        mov  word [time_left],LEVEL_TIME
        mov  byte [sec_sub],0
        mov  byte [sec_pending],0
        pop  ax
        ret

; NewGame - score and coins 0, lives 3, then ResetLevel
NewGame:
        mov  word [score],0
        mov  word [score+2],0
        mov  word [coins],0
        mov  word [lives],START_LIVES
        call ResetLevel
        ret

; StartDeath(pit) - begin the DYING state.  pit=0: hop up about 50 px first,
; pit=1: just keep falling.  Freezes enemies, clock and controls (they are
; only updated in PLAYING).
StartDeath:
        push bp
        mov  bp,sp
        mov  word [mario_vx],0
        mov  word [mario_vy],DEATH_HOP
        cmp  word [bp+4],0
        je   .go
        mov  word [mario_vy],0
.go:    mov  byte [on_ground],0
        mov  word [invuln_timer],0
        push ST_DYING
        call ChangeState
        pop  bp
        ret  2

; StartWin - flag pole touched: points by the row of Mario's feet, snap to the
; pole, freeze clock/controls (WIN SEQUENCE state)
; Rows 2-3: 5000, 4: 2000, 5: 800, 6-7: 400, 8: 100
StartWin:
        push ax
        push bx
        mov  ax,[flag_row]
        mov  bx,100
        cmp  ax,8
        jae  .award
        mov  bx,400
        cmp  ax,6
        jae  .award
        mov  bx,800
        cmp  ax,5
        jae  .award
        mov  bx,2000
        cmp  ax,4
        jae  .award
        mov  bx,5000

.award: push bx
        call AddScore
        mov  word [mario_x],POLE_X
        mov  word [mario_xf],0
        mov  word [mario_vx],0
        mov  word [mario_vy],0
        mov  byte [on_ground],0
        mov  word [invuln_timer],0
        mov  byte [facing],1
        push ST_WIN
        call ChangeState
        pop  bx
        pop  ax
        ret
