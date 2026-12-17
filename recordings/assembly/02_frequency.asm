; INSTRUMENT1 
AD          = $00   ; Attack = 0, Decay = 0
SR          = $F0   ; Sustain = 15, Release = 0
Gate_Tri    = $10   ; triangle bit
Gate_Saw    = $20   ; saw bit
Gate_Pulse  = $40   ; pulse bit
Gate_Noise  = $80   ; noise bit
PWM_DC      = 2048  ; Pulse width ~50%
WAIT_TIME   = 60    ; length for WAIT subroutine

.WORD ADDR
.WORD (LAST - 1)

.LOGICAL    ADDR

.include "constants.asm"            
    
MAIN        
            JSR CLEAR_SID

            LDA #$0F            ; Set main volume
            STA SID_FVOL
; PLAY_SOUND parameters: voice index, note, attack_decay, sustain_release, pwm duty cycle
TONE
            #PLAY_SOUND 0, A1, AD, SR, Gate_Tri, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
            
            #PLAY_SOUND 0, A2, AD, SR, Gate_Tri, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
            
            #PLAY_SOUND 0, A3, AD, SR, Gate_Tri, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
            
            #PLAY_SOUND 0, A4, AD, SR, Gate_Tri, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
            
            #PLAY_SOUND 0, A5, AD, SR, Gate_Tri, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
                        
            #PLAY_SOUND 0, A6, AD, SR, Gate_Tri, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
            
            #PLAY_SOUND 0, A7, AD, SR, Gate_Tri, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
            RTS
            
.include "sound.asm"

LAST

.ENDLOGICAL