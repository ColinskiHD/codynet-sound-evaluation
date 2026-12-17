JIFFIES   = $06       ; The jiffies (60ths of a second) timer count (2 bytes)
START     = $FF

VOICE_INDEX     = $D4
FREQ            = $D5           ; 2 Byte
ATTACK_DECAY    = $D7
SUSTAIN_RELEASE = $D8
GATE            = $D9
PWM             = $DA           ; 2 Byte

CLEAR_SID   CLI
            LDX #24             ; Clear SID Registers
_CLEAR      STZ SID_BASE,X
            DEX
            BPL _CLEAR
            RTS

PLAY_NOTE
        ; $D4-D8 must contain the values above.
        ; SID_FVOL Volume nibble must be > 0 to hear the Sound
        LDX VOICE_INDEX  
        LDA FREQ            
        STA SID_V1FL,X
        LDA FREQ+1          
        STA SID_V1FH,X
        LDA PWM            
        STA SID_V1PL,X
        LDA PWM+1            
        STA SID_V1PH,X
        LDA ATTACK_DECAY            
        STA SID_V1AD,X
        LDA SUSTAIN_RELEASE         
        STA SID_V1SR,X
        LDA GATE
        ORA #$01
        STA SID_V1CT,X
        RTS

END_NOTE                        ; release, set gate bit to zero
        LDA GATE
        AND #$FE
        STA SID_V1CT,X
        RTS

PLAY_SOUND .macro index, freq, attack_decay, sustain_release, wave, pwm
        LDX #\index*7
        STX VOICE_INDEX
        LDX #<\freq
        STX FREQ
        LDX #>\freq
        STX FREQ+1
        LDX #\attack_decay
        STX ATTACK_DECAY
        LDX #\sustain_release
        STX SUSTAIN_RELEASE
        LDX #\wave
        STX GATE
        LDX #<\pwm
        STX PWM
        LDX #>\pwm
        STX PWM+1
        JSR PLAY_NOTE
        .endmacro

NOTE .macro freq, len
        .WORD \freq
        .BYTE \len
        .endmacro
    
END_SOUND .macro index
        LDX #\index*7
        STX VOICE_INDEX
        JSR END_NOTE
        .endmacro

WAIT      
        ; Wait 4 seconds
        LDA JIFFIES
        STA START
    _LOOP
        LDA JIFFIES         
        SEC 
        SBC START
        CMP #WAIT_TIME
        BCC _LOOP
        RTS