DrawBorder:
        push bp
        mov  bp,sp
        push 0
        push 0
        push SCREEN_W
        push 4
        push word [bp+4]
        call FillRect
        push 0
        push 188
        push SCREEN_W
        push 4
        push word [bp+4]
        call FillRect
        push 0
        push 0
        push 4
        push 192
        push word [bp+4]
        call FillRect
        push 316
        push 0
        push 4
        push 192
        push word [bp+4]
        call FillRect
        pop  bp
        ret  2

; DrawTitleScreen(selection) - 0 = START highlighted, 1 = EXIT highlighted
DrawTitleScreen:
        push bp
        mov  bp,sp
        push ax
        push C_SKY
        call ClearFrame
        push 0                          ; ground strip with grass line
        push 160
        push SCREEN_W
        push 40
        push C_ORANGE
        call FillRect
        push 0
        push 160
        push SCREEN_W
        push 4
        push C_LGREEN
        call FillRect
        push C_RED
        call DrawBorder
        push 18                         ; title
        push str_title1
        push C_RED
        push 4
        call DrawCentered
        push 52
        push str_title2
        push C_YELLOW
        push 4
        call DrawCentered
        ; menu: highlighted entry gets a red bar
        cmp  word [bp+4],0
        jne  .s1
        push 100
        push 84
        push 120
        push 18
        push C_RED
        call FillRect

.s1:    push 100
        push 88
        push str_start
        push C_WHITE
        push 2
        call DrawString
        cmp  word [bp+4],1
        jne  .s2
        push 100
        push 112
        push 120
        push 18
        push C_RED
        call FillRect

.s2:    push 100
        push 116
        push str_exit
        push C_WHITE
        push 2
        call DrawString
        push 40                         ; decoration
        push 144
        push spr_mario_stand
        push 0
        call DrawSprite
        push 260
        push 144
        push spr_goomba
        push 0
        call DrawSprite
        push 176
        push str_help1
        push C_WHITE
        push 1
        call DrawCentered
        push 184
        push str_help2
        push C_WHITE
        push 1
        call DrawCentered
        cmp  byte [title_test],0
        je   .done
        call ColourTest            

.done:  pop  ax
        pop  bp
        ret  2

; DrawPausedOverlay - "PAUSED" box on top of the frozen picture
DrawPausedOverlay:
        push 90
        push 70
        push 140
        push 40
        push C_BLACK
        call FillRect
        push 92
        push 72
        push 136
        push 36
        push C_BLUE
        call FillRect
        push 82
        push str_paused
        push C_WHITE
        push 3
        call DrawCentered
        push 98
        push str_resume
        push C_YELLOW
        push 1
        call DrawCentered
        ret

; DrawLifeLost - world name, Mario icon and lives left
DrawLifeLost:
        push C_BLACK
        call ClearFrame
        push 60
        push str_world_big
        push C_WHITE
        push 3
        call DrawCentered
        push 128
        push 92
        push spr_mario_stand
        push 0
        call DrawSprite
        push 156
        push 98
        push str_x
        push C_WHITE
        push 2
        call DrawString
        push 172
        push 98
        push word [lives]
        push 0
        push 2
        push C_WHITE
        push 2
        call DrawNumber
        push C_BLUE
        call DrawBorder
        ret

; DrawComplete - Level Complete: score, coins, time left, bonus, final score
DrawComplete:
        push C_BLUE
        call ClearFrame
        push C_YELLOW
        call DrawBorder
        push 24
        push str_complete
        push C_YELLOW
        push 3
        call DrawCentered
        ; labels in white at x=60, values in yellow at x=200
        push 60
        push 64
        push str_score
        push C_WHITE
        push 2
        call DrawString
        push 200
        push 64
        push word [score_before]
        push word [score_before+2]
        push 6
        push C_YELLOW
        push 2
        call DrawNumber
        push 60
        push 82
        push str_coins
        push C_WHITE
        push 2
        call DrawString
        push 200
        push 82
        push word [coins]
        push 0
        push 2
        push C_YELLOW
        push 2
        call DrawNumber
        push 60
        push 100
        push str_timeleft
        push C_WHITE
        push 2
        call DrawString
        push 200
        push 100
        push word [time_left]
        push 0
        push 3
        push C_YELLOW
        push 2
        call DrawNumber
        push 60
        push 118
        push str_bonus
        push C_WHITE
        push 2
        call DrawString
        push 200
        push 118
        push word [bonus_val]
        push 0
        push 6
        push C_YELLOW
        push 2
        call DrawNumber
        push 60
        push 142
        push str_final
        push C_WHITE
        push 2
        call DrawString
        push 200
        push 142
        push word [score]
        push word [score+2]
        push 6
        push C_YELLOW
        push 2
        call DrawNumber
        push 170
        push str_enter
        push C_WHITE
        push 1
        call DrawCentered
        ret

; DrawGameOver - GAME OVER with the final score
DrawGameOver:
        push C_BLACK
        call ClearFrame
        push C_RED
        call DrawBorder
        push 50
        push str_gameover
        push C_RED
        push 5
        call DrawCentered
        push 104
        push str_final
        push C_WHITE
        push 2
        call DrawCentered
        push 136
        push 126
        push word [score]
        push word [score+2]
        push 6
        push C_YELLOW
        push 2
        call DrawNumber
        push 164
        push str_enter
        push C_WHITE
        push 1
        call DrawCentered
        ret

title_test      db 0
score_before    dw 0, 0
bonus_val       dw 0
str_title1      db 'SUPER MARIO',0
str_title2      db 'ENGINE',0
str_start       db 'START',0
str_exit        db 'EXIT',0
str_help1       db 'ARROWS MOVE  SPACE JUMP  SHIFT RUN',0
str_help2       db 'P PAUSE  ESC BACK  UP DOWN ENTER MENU',0
str_paused      db 'PAUSED',0
str_resume      db 'P RESUME  ESC TITLE',0
str_world_big   db 'WORLD 1-1',0
str_complete    db 'LEVEL COMPLETE',0
str_timeleft    db 'TIME LEFT',0
str_bonus       db 'BONUS',0
str_final       db 'FINAL SCORE',0
str_enter       db 'PRESS ENTER',0
str_gameover    db 'GAME OVER',0
