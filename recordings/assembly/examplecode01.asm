ADDR      = $0300
JIFFIES   = $06       ; The jiffies (60ths of a second) timer count (2 bytes)
START     = $FF

SID_BASE  = $D400

SID_V1FL  = SID_BASE+0
SID_V1FH  = SID_BASE+1
SID_V1PL  = SID_BASE+2
SID_V1PH  = SID_BASE+3
SID_V1CT  = SID_BASE+4
SID_V1AD  = SID_BASE+5
SID_V1SR  = SID_BASE+6

SID_FVOL  = SID_BASE+24

A4 = $1CD6

.WORD ADDR
.WORD (LAST - 1)

.LOGICAL    ADDR

MAIN
            CLI 
            LDA #$0F            ; Set main volume
            STA SID_FVOL

            LDA #<A4            ; Set low and high byte of voice 1 to A4 ($1CD6)
            STA SID_V1FL
            LDA #>A4
            STA SID_V1FH

            LDA #$29            ; Set Attack = 2, Decay = 9
            STA SID_V1AD
            LDA #$5C            ; Set Sustain = 5   , Release = 12
            STA SID_V1SR

            LDA #$21            ; Sawtooth and gate bit set: start tone
            STA SID_V1CT

            JSR WAIT_2          ; Waits about 2 seconds

            LDA #$20            ; Only sawtooth bit set: release tone
            STA SID_V1CT
            RTS

WAIT_2     
        ; Wait 2 seconds
        LDA JIFFIES
        STA START
    _LOOP
        LDA JIFFIES         
        SEC 
        SBC START
        CMP #120
        BCC _LOOP
        RTS

LAST

.ENDLOGICAL