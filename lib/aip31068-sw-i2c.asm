; "lib/via-sw-i2c.asm" needed before including this source

AIP31068_ADDR equ %0111110

; control byte

; c0 = 0 for last control byte, data byte stream is following until I2C stop
; c0 = 1 means another command word is following
; rs = 0 for command byte
; rs = 1 for data byte
AIP31068_CTRL_BYTE_C0       equ %10000000
AIP31068_CTRL_BYTE_RS       equ %01000000

; commands

; clear display by filling $20 spacebar entire DDRAM
; and set DDRAM address to 0
AIP31068_CMD_DISP_CLEAR     equ %00000001

; set DDRAM address to 0 and reset display shift
AIP31068_CMD_RETURN         equ %00000010

; each DDRAM write
; id = 0 decrease DDRAM address
; id = 1 increase DDRAM address
; meanwhile when sh = 1
; id = 0 shift display left
; id = 1 shift display right
AIP31068_CMD_INPUT_MODE     equ %00000100
AIP31068_CMD_INPUT_MODE_ID  equ %00000010
AIP31068_CMD_INPUT_MODE_SH  equ %00000001

; d = 1/0 turn on/off display
; c = 1/0 show/hide cursor
; b = 1/0 turn on/off cursor blink
AIP31068_CMD_DISP_ONOFF     equ %00001000
AIP31068_CMD_DISP_ONOFF_D   equ %00000100
AIP31068_CMD_DISP_ONOFF_C   equ %00000010
AIP31068_CMD_DISP_ONOFF_B   equ %00000001

; when sc = 0
; rl = 0 move cursor left
; rl = 1 move cursor right
; when sc = 1
; rl = 0 shift display left
; rl = 1 shift display right
AIP31068_CMD_CUR_BLINK_MOVE     equ %00010000
AIP31068_CMD_CUR_BLINK_MOVE_SC  equ %00001000
AIP31068_CMD_CUR_BLINK_MOVE_RL  equ %00000100

; n = 0 for 1 line
; n = 1 for 2 lines
; f = 0 char size 5x8
; f = 1 char size 5x11
AIP31068_CMD_FUNCTION_SETUP     equ %00100000
AIP31068_CMD_FUNCTION_SETUP_N   equ %00001000
AIP31068_CMD_FUNCTION_SETUP_F   equ %00000100

; 5x8  - 3-bit for char code, 3-bit for row
;        D2-D0 for DDRAM char code
; 5x11 - 2-bit for char code, 4-bit for row (only first 11 rows used)
;        D2-D1 for DDRAM char code
; range $00-$3F
AIP31068_CMD_SET_CGRAM_ADDR     equ %01000000

; 1 line mode - $00-$40
; 2 line mode - $00-$27 for line 1, $40-$67 for line 2
; range $00-$7F
AIP31068_CMD_SET_DDRAM_ADDR     equ %10000000

; subroutines

; A - command
AiP31068_SendCmd
    pshs    a
    pshs    a

    jsr     I2C_Start

    I2C_LDA_ADDR_WR AIP31068_ADDR
    jsr     I2C_WriteByte
    
    lda     #$00
    jsr     I2C_WriteByte   ; control byte

    puls    a
    jsr     I2C_WriteByte   ; data

    jsr     I2C_Stop

    puls    a

    rts

; A - data to send
AiP31068_SendByte
    pshs    a
    pshs    a

    jsr     I2C_Start

    I2C_LDA_ADDR_WR AIP31068_ADDR
    jsr     I2C_WriteByte

    lda     #AIP31068_CTRL_BYTE_RS
    jsr     I2C_WriteByte

    puls    a
    jsr     I2C_WriteByte

    jsr     I2C_Stop

    rts

; X - address of string
AiP31068_SendStr
    pshs    a,x

    jsr     I2C_Start

    I2C_LDA_ADDR_WR AIP31068_ADDR
    jsr     I2C_WriteByte

    lda     #AIP31068_CTRL_BYTE_RS
    jsr     I2C_WriteByte

1   ; loop
    lda     ,x+
    beq     1f
    jsr     I2C_WriteByte
    bra     1b

1   ; end
    jsr     I2C_Stop

    puls    a,x

    rts
