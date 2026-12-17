; INSTRUMENT1 
AD          = $00   ; Attack = 0, Decay = 0
SR          = $F0   ; Sustain = 15, Release = 0
Gate_Tri    = $10   ; triangle bit
Gate_Tri_Ringmod = $15   ; triangle + ringmod bit
Gate_Saw    = $20   ; saw bit
Gate_Saw_Sync = $23   ; saw + sync bit
Gate_Pulse  = $40   ; pulse bit
Gate_Noise  = $80   ; noise bit
PWM_DC      = 2048  ; Pulse width ~50%
WAIT_TIME   = 120    ; length for WAIT subroutine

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
            ; give voice 3 a frequency for voice 1 sync/ringmod
            LDA #<A3
            STA SID_V3FL
            LDA #>A3
            STA SID_V3FH

            #PLAY_SOUND 0, D5, AD, SR, Gate_Saw_Sync, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT

            #PLAY_SOUND 0, D5, AD, SR, Gate_Tri_Ringmod, $00
            JSR WAIT
            #END_SOUND 0
            JSR WAIT
            RTS
.include "sound.asm"

LAST

.ENDLOGICAL